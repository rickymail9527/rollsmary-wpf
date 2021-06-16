SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetForeignTranDtl]
(
	@pRowID BIGINT = -1
	,@pAgentCodeIn VARCHAR(14) = ''
	,@pRefNo VARCHAR(20) = ''
	,@pStartDate DATETIME2 = ''
	,@pEndDate DATETIME2 = ''
	,@pSettleDate DATETIME2 = ''
	,@pStatus VARCHAR(5) = ''
	,@pForeignTourNo varchar(20) = ''
	,@pPageSize INT = 20
	,@pPageNum INT = 1
)
AS
BEGIN
	;WITH cteAllForeignTran AS (
	   SELECT eft.RowID, eft.wForeignTourNo, eft.wRefNo, eft.wForeignType, eft.wCurrCode, eft.wGameSiteCode, eft.wCountryCode, eft.wCustomerRID, eft.wCustCName, eft.wCustExtID, eft.wCustExtName,
	   eft.wSPIOURefNo, eft.wCompCommRate, eft.wCompDrinkRate, eft.wCompDiscountRebateRate, eft.wEndDate, eft.wAgentCodeIn, eft.wCurDateTime FROM dbo.eForeignTran AS eft
	   UNION ALL
	   SELECT vft.RowID, vft.wForeignTourNo, vft.wRefNo, vft.wForeignType, vft.wCurrCode, vft.wGameSiteCode, vft.wCountryCode, vft.wCustomerRID, vft.wCustCName, vft.wCustExtID, vft.wCustExtName,
	   vft.wSPIOURefNo, vft.wCompCommRate, vft.wCompDrinkRate, vft.wCompDiscountRebateRate, vft.wEndDate, vft.wAgentCodeIn, vft.wCurDateTime FROM arch.vwForeignTran AS vft
	),
	cteAllForeignTranAgent AS (
	   SELECT efta.wForeignTranRID FROM dbo.eForeignTranAgent AS efta
	   UNION ALL
	   SELECT vfta.wForeignTranRID FROM arch.vwForeignTranAgent AS vfta
	),
	cteAllForeignTranDtl AS (
		  SELECT eftd.RowID, eftd.wForeignTranRID, eftd.wSeqNo, eftd.wRolling, eftd.wCapital, eftd.wWinLoss, eftd.wStatusForeign FROM dbo.eForeignTranDtl AS eftd
		  UNION ALL
		  SELECT vftd.RowID, vftd.wForeignTranRID, vftd.wSeqNo, vftd.wRolling, vftd.wCapital, vftd.wWinLoss, vftd.wStatusForeign FROM arch.vwForeignTranDtl AS vftd
	),
	cteAllForeignTranDtlInOut AS (
		  SELECT eftdio.wAmount, eftdio.wForeignTranDtlRID, eftdio.wInOutType FROM dbo.eForeignTranDtlInOut AS eftdio
		  UNION ALL
		  SELECT vftdio.wAmount, vftdio.wForeignTranDtlRID, vftdio.wInOutType FROM arch.vwForeignTranDtlInOut AS vftdio
	),
	cteAllForeignTranDtlRoll AS (
		  SELECT wRolling, wCapital, wForeignTranDtlRID FROM dbo.eForeignTranDtlRoll AS eftdr
		  UNION ALL
		  SELECT wRolling, wCapital, wForeignTranDtlRID FROM arch.vwForeignTranDtlRoll AS vftdr
	),
	cteForeignTranSeqNo AS (
		SELECT        
			eft.wForeignTranRID, 
			MAX(eft.wSeqNo) AS wLastSeqNo, 
			SUM(ISNULL(eftdr.wRolling, eft.wRolling)) AS wRolling,
			SUM(ISNULL(eftdr.wCapital, eft.wCapital)) AS wCapital,
			SUM(eft.wWinLoss) AS wWinLoss
		FROM cteAllForeignTranDtl eft
		LEFT JOIN cteAllForeignTranDtlRoll eftdr
			ON eft.RowID = eftdr.wForeignTranDtlRID
		WHERE 
			(eft.wStatusForeign <> '9')
		GROUP BY eft.wForeignTranRID
	), 
	cteTurnoverTranSum AS (
		SELECT tt.ForeignTranRid,
		       wTotalTurnoverBetAmt = SUM(tt.TotalAmt),
		       wTotalTurnoverWinLossAmt = SUM(tt.WinLossAmt) 
		FROM SUNERP.dbo.TurnoverTran tt
		INNER JOIN dbo.eForeignTranDtl ftd ON ftd.RowID = tt.ForeignTranDtlRid AND ftd.wForeignTranRID = tt.ForeignTranRid
		WHERE tt.[Status] = 'A' AND ftd.wStatusForeign <> '9'
		GROUP BY tt.ForeignTranRid
	),
	cteForeginTranDtlRollTotal AS (
		SELECT 
               eftdr.wForeignTranDtlRID,
               SUM(eftdr.wCapital) AS wCapital,
               SUM(eftdr.wRolling) AS wRolling
		FROM cteAllForeignTranDtlRoll eftdr
		GROUP BY eftdr.wForeignTranDtlRID
	),
	cteMainCompInvolve AS (
		SELECT 
			DISTINCT cteAllForeignTranAgent.wForeignTranRID
		FROM 
			cteAllForeignTranAgent), 
	cteCashInOutByForeignTranRID AS (
		SELECT
			dtl.wForeignTranRID, 
			d.RowID, 
			d.wForeignTourNo, 
			d.wRefNo, 
			SUM(inout.wAmount) AS totalCash
		FROM            
			cteAllForeignTranDtlInOut AS inout 
		INNER JOIN cteAllForeignTranDtl AS dtl 
			ON inout.wForeignTranDtlRID = dtl.RowID 
		INNER JOIN cteAllForeignTran AS d 
			ON dtl.wForeignTranRID = d.RowID
		WHERE        
			inout.wInOutType IN ('CASH', 'TIPS')
		GROUP BY 
			d.wRefNo, 
			d.wForeignTourNo, 
			dtl.wForeignTranRID, 
			d.RowID), 
	cteExpInoutByForeignTranRID AS (
		SELECT
			d.wForeignTourNo, 
			SUM(inout.wAmount) AS wTotalTourExp
		FROM
			cteAllForeignTranDtlInOut AS inout 
		INNER JOIN cteAllForeignTranDtl AS dtl 
			ON inout.wForeignTranDtlRID = dtl.RowID 
		INNER JOIN cteAllForeignTran AS d 
			ON dtl.wForeignTranRID = d.RowID
		WHERE
			inout.wInOutType = 'EXP'
		GROUP BY d.wForeignTourNo
	),cteData
	AS (

    SELECT 
	   otd.RowID, 
	   otd.wForeignTranRID, 
	   ISNULL(cashInout.totalCash , 0)AS wTotalCash, 
	   ot.wForeignType, 
	   ot.wForeignTourNo, 
	   ISNULL(expInout.wTotalTourExp , 0)AS wTotalTourExp, 
	   otd.wSeqNo, 
	   otd.wCompNo, 
	   otd.wCageCodeIn, 
	   otd.wCurDateTime, 
	   otd.wDate, 
	   otd.wShift, 
	   otd.wGunterID, 
	   otd.wPeriodCodeIn, 
	   otd.wGameSite, 
	   otd.wGameSiteTax, 
	   otd.wAgentCodeIn, 
	   otd.wRollTranNo, 
	   otd.wCommType, 
	   otd.wCommRate, 
	   otd.wTableName, 
	   otd.wPlayType, 
	   otd.wRemark, 
	   otd.wStatusPlace, 
	   otd.wStatusForeign, 
	   otd.wStatusSMS, 
	   --ISNULL(cftdr.wCapital, otd.wCapital) AS wCapital, 
	   otd.wCapital,
	   otd.wCapitalTemp, 
	   otd.wCapitalTempSMS, 
	   otd.wCapitalCurrCode, 
	   otd.wCapitalFxRate, 
	   otd.wCustAmount, 
	   otd.wCustCurrCode, 
	   otd.wCustFxRate, 
	   otd.wSettleCurrCode, 
	   otd.wAmount, 
	   ISNULL(cftdr.wRolling, otd.wRolling) AS wRolling, 
	   otd.wWinLoss, 
	   otd.wUpdBy, 
	   otd.wUpdDt, 
	   otd.wStartBy, 
	   otd.wEndBy, 
	   otd.wSendAgentSMS, 
	   otd.wOpenBalance, 
	   otd.wOpenBalanceRemark, 
	   otd.wMainDailySeqNo, 
	   otd.wGunterLogin, 
	   otd.wGunterPassword, 
	   otd.wExternalAgentCodeName, 
	   otd.wFollowStaff,
       otd.wFollowStaffTel,
	   otd.wCapitalFxRateDiv, 
	   otd.wCustFxRateDiv, 
	   otd.wCapitalTempRemark, 
	   otd.wCustToCompFxRate, 
	   otd.wCustToCompFxRateDiv, 
	   otd.wCapitalToCompFxRate, 
	   otd.wCapitalToCompFxRateDiv, 
	   otd.wOnTableCapitalAmt, 
       otd.wCapitalThisGame,
	   ISNULL(ma.wAgentCode, otd.wExternalAgentCodeName) AS wAgentCode, 
	   ISNULL(ma.wAgentCode_Display, otd.wExternalAgentCodeName) AS wAgentCode_Display, 
	   ISNULL(ma.wCName, otd.wExternalAgentCodeName) AS wAgentCName, 
	   p.wCName AS wUpdCName, 
	   p.wName AS wUpdEName, 
	   pS.wCName AS wStartByCName, 
	   pE.wCName AS wEndByCName, 
	   lu.wParentCode AS wLocation, 
	   ot.wCurrCode, 
	   ot.wGameSiteCode, 
	   ot.wCountryCode, 
	   ot.wCustomerRID, 
	   ISNULL(c.wCustCName, ot.wCustCName) AS wCustCName, 
	   ot.wCustExtID, 
	   ot.wCustExtName, 
	   (CASE WHEN ISNULL(ot.wCustExtID, '') <> '' THEN 
		  ot.wCustExtName 
	   ELSE 
		  ISNULL(c.wCustCName, ot.wCustCName) 
	   END) AS wCustomerName_Mix,
	   ISNULL(seq.wRolling, 0) AS wTotalCurRolling, 
	   ISNULL(seq.wWinLoss, 0) AS wTotalCurWinLoss, 
	   ISNULL(cftdr.wCapital, otd.wCapital) AS wLastSeqCapital, 
	   otdLast.wCustCurrCode AS wLastSeqCustCurrency, 
	   otdLast.wCapitalCurrCode AS wLastSeqCapitalCurrency, 
	   dbo.fnZeroThanOneElseValue(otdLast.wCustFxRate) / dbo.fnZeroThanOneElseValue(otd.wCustFxRateDiv) AS wLastSeqCustFxRate, 
	   dbo.fnZeroThanOneElseValue(otdLast.wCapitalFxRate) / dbo.fnZeroThanOneElseValue(otd.wCapitalFxRateDiv) AS wLastSeqCapitalFxRate, 
	   otdLast.wCommRate AS wLastSeqCommRate, 
	   curCust.wCName AS wLastSeqCustCurrencyCName, 
	   curCap.wCName AS wLastSeqCapitalCurrencyCName, 
	   ot.wRefNo, 
	   ot.wSPIOURefNo, 
	   ot.RowID AS wHRowID, 
	   ot.wCompCommRate, 
	   ot.wCompDrinkRate, 
	   ot.wCompDiscountRebateRate, 
	   ot.wEndDate, 
	   seq.wLastSeqNo, 
	   lu.wTitle AS wGameSiteName, 
	   CAST('' AS nvarchar(50))AS wNewGameSite, 
	   ISNULL(CASE WHEN cteInvolve.wForeignTranRID IS NULL THEN 
				CONVERT(smallint , 0)
			 ELSE comp.wHaveStaff END, 0)AS wHaveStaff, 
	   'N' AS wIsAdminMode, 
	   otd.wDrinkRate, 
	   otd.wDiscountRebateRate, 
	   'N' AS wAddCustType, 
	   otd.wCapitalType, 
	   otd.wExpense, 
	   otd.wCashOut, 
	   otd.wCreditDay, 
	   otd.wAirTicketRebate, 
	   otd.wInDateTime, 
	   otd.wOutDateTime, 
	   otd.wAuthBy, 
	   otd.wPoint,
	   otd.wCreditExpireDate,
	   otd.wQuickRepayDay,
	   otd.wQuickRepayExpireDate,
	   otd.wQuickRepayCommRebateRate,
	   otd.wForeignCashRollQuickRepayRebateRate,
	   otd.wGambleTableDownAmt,
	   otd.wGambleTableUpAmt,
	   otd.wCapitalTmpStr,
	   otd.wIsTourFinish,
	   wSessionID = ISNULL(tt.RouteSessionID, ''), -- SessionID
	   wIsTurnoverTran  = IIF(tt.RowID > 0, 'Y', 'N'), -- 是否雙面轉碼
	   wTurnoverTranDt = ISNULL(tt.CageDate, CAST('0001-01-01' AS DATE)), -- 月結
	   wTurnoverTranBetAmt = ISNULL(tt.TotalAmt, 0), -- 投注額
	   wTurnoverTranWinLossAmt = ISNULL(tt.WinLossAmt, 0), -- 輸贏數
	   wTurnoverTranPoint = ISNULL(otd.wDrinkRate, 0) * ISNULL(tt.TotalAmt, 0), -- 累積當地積分
	   wTotalTurnoverBetAmt = ISNULL(ttsum.wTotalTurnoverBetAmt, 0), -- 總投注額
	   wTotalTurnoverWinLossAmt = ISNULL(ttsum.wTotalTurnoverWinLossAmt, 0) -- 總輸贏數
    FROM cteAllForeignTran AS ot 
    INNER JOIN dbo.eForeignTranDtl AS otd 
	   ON ot.RowID = otd.wForeignTranRID
    LEFT OUTER JOIN cteCashInOutByForeignTranRID AS cashInout 
	   ON cashInout.wForeignTranRID = otd.wForeignTranRID
    LEFT OUTER JOIN cteExpInoutByForeignTranRID AS expInout 
	   ON expInout.wForeignTourNo = ot.wForeignTourNo 
    LEFT OUTER JOIN cteForeignTranSeqNo AS seq 
	   ON ot.RowID = seq.wForeignTranRID
	LEFT JOIN cteForeginTranDtlRollTotal cftdr
		ON cftdr.wForeignTranDtlRID = otd.RowID
    LEFT OUTER JOIN	dbo.mAgent AS ma 
	   ON otd.wAgentCodeIn = ma.wAgentCodeIn 
    LEFT OUTER JOIN	dbo.mCustomer AS c 
	   ON c.RowID = ot.wCustomerRID 
	   AND ot.wAgentCodeIn = c.wAgentCodeIn 
	   AND c.wStatus = 'A' 
    LEFT OUTER JOIN dbo.mUsr AS p 
	   ON p.RowID = otd.wUpdBy
    LEFT OUTER JOIN dbo.mLookUp AS lu 
	   ON lu.wType = 'F_GAMESITE' 
	   AND lu.wCode = ot.wGameSiteCode
    LEFT OUTER JOIN dbo.eForeignTranDtl AS otdLast 
	   ON ot.RowID = otdLast.wForeignTranRID AND otdLast.wSeqNo = seq.wLastSeqNo
    LEFT OUTER JOIN dbo.mCurrency AS curCust 
	   ON curCust.wCurrCode = otdLast.wCustCurrCode
    LEFT OUTER JOIN dbo.mCurrency AS curCap 
	   ON curCap.wCurrCode = otdLast.wCapitalCurrCode
    LEFT OUTER JOIN dbo.mCompany AS comp
        ON otd.wGameSite = comp.wCompNo
        AND comp.wStatus = 'A'
        AND comp.wHaveStaff = 1
    LEFT OUTER JOIN cteMainCompInvolve AS cteInvolve
	   ON cteInvolve.wForeignTranRID = ot.RowID
    LEFT OUTER JOIN dbo.mUsr AS pS
        ON pS.RowID = otd.wStartBy
    LEFT OUTER JOIN dbo.mUsr AS pE
        ON pE.RowID = otd.wEndBy
    LEFT JOIN SUNERP.dbo.TurnoverTran tt ON tt.ForeignTranRid = otd.wForeignTranRID AND tt.ForeignTranDtlRid = otd.RowID AND tt.[Status] = 'A'
    LEFT JOIN cteTurnoverTranSum ttsum ON ttsum.ForeignTranRid = otd.wForeignTranRID
	WHERE (
			otd.RowID = @pRowID
			OR ISNULL(@pRowID, -1) = -1
			)
		AND (
			otd.wAgentCodeIn = @pAgentCodeIn
			OR ISNULL(@pAgentCodeIn, '') = ''
			)
		AND (
			ot.wRefNo = @pRefNo
			OR ISNULL(@pRefNo, '') = ''
			)
		AND (
			ot.wEndDate = @pSettleDate
			OR ISNULL(@pSettleDate, '') = ''
			)
		AND (
			otd.wStatusForeign = @pStatus
			OR ISNULL(@pStatus, '') = ''
			)
		AND (
			ot.wForeignTourNo = @pForeignTourNo
			OR ISNULL(@pForeignTourNo, '0') = '0'
			OR @pForeignTourNo = ''
			)
		AND (
			(ot.wCurDateTime BETWEEN @pStartDate AND @pEndDate)
			OR ISNULL(@pStartDate, '') = ''
			)
	),cteCnt
	AS (
		SELECT count(cd.RowID) AS wCnt
		FROM cteData cd
		)
	SELECT *
	FROM cteData cd
		,cteCnt cc
	ORDER BY 
		cd.wUpdDt DESC OFFSET @pPageSize * (@pPageNum - 1) ROWS

	FETCH NEXT @pPageSize ROWS ONLY

END
GO

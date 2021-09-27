SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetBPlayTranDtl_PLACE] (
    @pAgentCodeIn VARCHAR(14)
	,@pBPlayTranRefNo VARCHAR(20)
	,@pPageSize INT = 20
	,@pPageNum INT = 1
	)
AS
BEGIN
	SET NOCOUNT ON;

	WITH cteAllBplayTran
	AS (
	   SELECT RowID, wCurrCode, wCountryCode, wCustomerRID, wCustCName, wCustExtID, wCustExtName, wRefNo, wCompCommRate, wCompDrinkRate,
	   wCompDiscountRebateRate, wEndDate, wCapLimit, wGuarantor, wExchangeStatus, wCapLimitAmt, wForeignType, wForeignCommRate,
	   wIsSecretPlay, wIsMaxIOU, wStoreLocal, wLocalFxRate, wMaxIOUHoldAmt, wBPlayType, wIsStoreLocal, wTelbSessionID, wTelebetRid,
	   wExchangeCurrCode, wIOURtnDigit, wRollSource, wIsDiffRate, wTelebetSessionID, wCurDateTime, wCageCodeIn, wAgentCodeIn 
	   FROM dbo.eBPlayTran AS ebpt WITH (NOLOCK)
	   UNION ALL
	   SELECT RowID, wCurrCode, wCountryCode, wCustomerRID, wCustCName, wCustExtID, wCustExtName, wRefNo, wCompCommRate, wCompDrinkRate,
	   wCompDiscountRebateRate, wEndDate, wCapLimit, wGuarantor, wExchangeStatus, wCapLimitAmt, wForeignType, wForeignCommRate,
	   wIsSecretPlay, wIsMaxIOU, wStoreLocal, wLocalFxRate, wMaxIOUHoldAmt, wBPlayType, wIsStoreLocal, wTelbSessionID, wTelebetRid,
	   wExchangeCurrCode, wIOURtnDigit, wRollSource, wIsDiffRate, wTelebetSessionID, wCurDateTime, wCageCodeIn, wAgentCodeIn 
	   FROM arch.vwBPlayTran AS vbpt WITH (NOLOCK)
	)
	,cteAllBplayTranDtl
	AS (
	   SELECT RowID ,wBPlayTranRID ,wSeqNo ,wCompNo ,wCageCodeIn ,wCurDateTime,wDate ,wShift ,wGunterID,wPeriodCodeIn ,wGameSite,
	   wGameSiteTax,wAgentCodeIn,wRollTranNo,wCommType,wCommRate,wTableName,wPlayType,wRemark,wStatusPlace,wStatusBPlay,wStatusSMS,
	   wCapital,wCapitalTemp,wCapitalTempSMS,wCapitalCurrCode,wCapitalFxRate,wCustAmount,wCustCurrCode,wCustFxRate,wSettleCurrCode,
	   wAmount,wRolling,wWinLoss,wUpdBy,wUpdDt,wStartBy,wEndBy,wSendAgentSMS,wOpenBalance,wOpenBalanceRemark,wMainDailySeqNo,wGunterLogin,
	   wGunterPassword,wExternalAgentCodeName,wFollowStaff,wCapitalFxRateDiv,wCustFxRateDiv,wCapitalTempRemark,wCustToCompFxRate,wCustToCompFxRateDiv,
	   wCapitalToCompFxRate,wCapitalToCompFxRateDiv,wOnTableCapitalAmt,wChipCode,wDrinkRate,wDiscountRebateRate,wCapitalType,
	   wExpense,wCashOut,wCreditDay,wAirTicketRebate,wTableCheckOutAmt,wCustType,wAuthBy,wRollAmount 
	   FROM dbo.eBPlayTranDtl AS ebptd WITH (NOLOCK)
	   UNION ALL
	   SELECT RowID ,wBPlayTranRID ,wSeqNo ,wCompNo ,wCageCodeIn ,wCurDateTime,wDate ,wShift ,wGunterID,wPeriodCodeIn ,wGameSite,
	   wGameSiteTax,wAgentCodeIn,wRollTranNo,wCommType,wCommRate,wTableName,wPlayType,wRemark,wStatusPlace,wStatusBPlay,wStatusSMS,
	   wCapital,wCapitalTemp,wCapitalTempSMS,wCapitalCurrCode,wCapitalFxRate,wCustAmount,wCustCurrCode,wCustFxRate,wSettleCurrCode,
	   wAmount,wRolling,wWinLoss,wUpdBy,wUpdDt,wStartBy,wEndBy,wSendAgentSMS,wOpenBalance,wOpenBalanceRemark,wMainDailySeqNo,wGunterLogin,
	   wGunterPassword,wExternalAgentCodeName,wFollowStaff,wCapitalFxRateDiv,wCustFxRateDiv,wCapitalTempRemark,wCustToCompFxRate,wCustToCompFxRateDiv,
	   wCapitalToCompFxRate,wCapitalToCompFxRateDiv,wOnTableCapitalAmt,wChipCode,wDrinkRate,wDiscountRebateRate,wCapitalType,
	   wExpense,wCashOut,wCreditDay,wAirTicketRebate,wTableCheckOutAmt,wCustType,wAuthBy,wRollAmount 
	   FROM arch.vwBPlayTranDtl AS vbptd WITH (NOLOCK)
	)
	, cteAllBPlayTranAgent
	AS (
	   SELECT RowID, wBPlayTranRID FROM dbo.eBPlayTranAgent AS ebpta WITH (NOLOCK)
	   UNION ALL
	   SELECT RowID, wBPlayTranRID FROM arch.vwBPlayTranAgent AS vbpta WITH (NOLOCK)
	)
	,cteBPlayTranSeqNo
	AS (
		SELECT wBPlayTranRID
			,MAX(wSeqNo) AS wLastSeqNo
			,SUM(wRolling) AS wRolling
			,SUM(wWinLoss) AS wWinLoss
		FROM cteAllBplayTranDtl
		WHERE (wStatusBPlay <> '9')
		GROUP BY wBPlayTranRID
		)
		,cteMainCompInvolve
	AS (
		SELECT DISTINCT wBPlayTranRID
		FROM cteAllBPlayTranAgent AS eft
		)
		,cteBPlayInOut 
	AS (
		SELECT wBPlayTranDtlRID,SUM(wAmount) AS wTips FROM dbo.eBPlayTranDtlInOut GROUP BY wBPlayTranDtlRID
		)
		,cteData
	AS (
		SELECT otd.RowID
			,otd.wBPlayTranRID
			,ot.wBPlayType
			,otd.wSeqNo
			,otd.wCompNo
			,otd.wCageCodeIn
			,otd.wCurDateTime
			,otd.wDate
			,otd.wShift
			,otd.wGunterID
			,otd.wPeriodCodeIn
			,otd.wGameSite
			,otd.wGameSiteTax
			,otd.wAgentCodeIn
			,otd.wRollTranNo
			,otd.wCommType
			,otd.wCommRate
			,otd.wTableName
			,otd.wPlayType
			,otd.wRemark
			,otd.wStatusPlace
			,otd.wStatusBPlay
			,otd.wStatusSMS
			,otd.wCapital
			,otd.wCapitalTemp
			,otd.wCapitalTempSMS
			,otd.wCapitalCurrCode
			,otd.wCapitalFxRate
			,otd.wCustAmount
			,otd.wCustCurrCode
			,otd.wCustFxRate
			,otd.wSettleCurrCode
			,otd.wAmount
			,otd.wRolling
			,otd.wWinLoss
			,otd.wUpdBy
			,otd.wUpdDt
			,otd.wStartBy
			,otd.wEndBy
			,otd.wSendAgentSMS
			,otd.wOpenBalance
			,otd.wOpenBalanceRemark
			,otd.wMainDailySeqNo
			,otd.wGunterLogin
			,otd.wGunterPassword
			,otd.wExternalAgentCodeName
			,otd.wFollowStaff
			,otd.wCapitalFxRateDiv
			,otd.wCustFxRateDiv
			,otd.wCapitalTempRemark
			,otd.wCustToCompFxRate
			,otd.wCustToCompFxRateDiv
			,otd.wCapitalToCompFxRate
			,otd.wCapitalToCompFxRateDiv
			,otd.wOnTableCapitalAmt
			,otd.wChipCode
			,ISNULL(ma.wAgentCode, otd.wExternalAgentCodeName) AS wAgentCode
			,ISNULL(ma.wAgentCode_Display, otd.wExternalAgentCodeName) AS wAgentCode_Display
			,ISNULL(ma.wCName, otd.wExternalAgentCodeName) AS wAgentCName
			,p.wCName AS wUpdByCName
			,p.wName AS wUpdEName
			,pS.wCName AS wStartByCName
			,pE.wCName AS wEndByCName
			,ot.wCurrCode
			,ot.wCountryCode
			,ot.wCustomerRID
			,ISNULL(c.wCustCName, ot.wCustCName) AS wCustCName
			,ot.wCustExtID
			,ot.wCustExtName
			,(CASE WHEN isnull(ot.wCustExtID, '') <> '' THEN ot.wCustExtName ELSE ISNULL(c.wCustCName, ot.wCustCName) END) AS wCustomerName_Mix
			,ISNULL(seq.wRolling, 0) AS wTotalCurRolling
			,ISNULL(seq.wWinLoss, 0) AS wTotalCurWinLoss
			,otdLast.wCapital AS wLastSeqCapital
			,otdLast.wCustCurrCode AS wLastSeqCustCurrency
			,otdLast.wCapitalCurrCode AS wLastSeqCapitalCurrency
			,dbo.fnZeroThanOneElseValue(otdLast.wCustFxRate) / dbo.fnZeroThanOneElseValue(otd.wCustFxRateDiv) AS wLastSeqCustFxRate
			,dbo.fnZeroThanOneElseValue(otdLast.wCapitalFxRate) / dbo.fnZeroThanOneElseValue(otd.wCapitalFxRateDiv) AS wLastSeqCapitalFxRate
			,otdLast.wCommRate AS wLastSeqCommRate
			,curCust.wCName AS wLastSeqCustCurrencyCName
			,curCap.wCName AS wLastSeqCapitalCurrencyCName
			,ot.wRefNo
			,ot.wCompCommRate
			,ot.wCompDrinkRate
			,ot.wCompDiscountRebateRate
			,ot.wEndDate
			,seq.wLastSeqNo
			,comp.wCName AS wGameSiteName
			,ISNULL((CASE WHEN cteInvolve.wBPlayTranRID IS NULL THEN CONVERT(SMALLINT, 0) ELSE comp.wHaveStaff END), 0) AS wHaveStaff
			,'N' AS wIsAdminMode
			,otd.wDrinkRate
			,otd.wDiscountRebateRate
			,'N' AS wAddCustType
			,otd.wCapitalType
			,otd.wExpense
			,otd.wCashOut
			,otd.wCreditDay
			,otd.wAirTicketRebate
			,otd.wTableCheckOutAmt
			,otd.wCustType
			,ot.wCapLimit
			,ot.wGuarantor
			,ISNULL(ot.wExchangeStatus, 'N') AS wExchangeStatus
			,ISNULL(ot.wCapLimitAmt, 0) AS wCapLimitAmt
			,ot.wForeignType
			,ot.wForeignCommRate
			,ISNULL(ot.wIsSecretPlay, 'N') AS wIsSecretPlay
			,ISNULL(ot.wIsMaxIOU, 'N') AS wIsMaxIOU
			,ISNULL(ot.wStoreLocal, 0) AS wStoreLocal
			,ISNULL(ot.wLocalFxRate, 0) AS wLocalFxRate
			,ISNULL(ot.wMaxIOUHoldAmt, 0) AS wMaxIOUHoldAmt
			,ISNULL(ot.wIsStoreLocal, 'N') AS wIsStoreLocal
			,otdLast.RowID AS wLastBPlayTranDtlRID
			,otd.wAuthBy
			,ISNULL(cteIO.wTips,0) AS wTips
		FROM cteAllBplayTran AS ot
		INNER JOIN cteAllBplayTranDtl AS otd
			ON ot.RowID = otd.wBPlayTranRID
		LEFT OUTER JOIN cteBPlayTranSeqNo AS seq
			ON ot.RowID = seq.wBPlayTranRID
		LEFT OUTER JOIN cteAllBplayTranDtl AS otdLast
			ON ot.RowID = otdLast.wBPlayTranRID
				AND otdLast.wSeqNo = seq.wLastSeqNo
		LEFT OUTER JOIN dbo.mAgent AS ma
			ON otd.wAgentCodeIn = ma.wAgentCodeIn
		LEFT OUTER JOIN dbo.mUsr AS p
			ON p.RowID = otd.wUpdBy
		LEFT OUTER JOIN dbo.mUsr AS pS
			ON pS.RowID = otd.wStartBy
		LEFT OUTER JOIN dbo.mUsr AS pE
			ON pE.RowID = otd.wEndBy
		LEFT OUTER JOIN dbo.mCustomer AS c
			ON c.RowID = ot.wCustomerRID
				AND ot.wAgentCodeIn = c.wAgentCodeIn
				AND c.wStatus = 'A'
		LEFT OUTER JOIN dbo.mCurrency AS curCust
			ON curCust.wCurrCode = otdLast.wCustCurrCode
		LEFT OUTER JOIN dbo.mCurrency AS curCap
			ON curCap.wCurrCode = otdLast.wCapitalCurrCode
		LEFT OUTER JOIN dbo.mCompany AS comp
			ON otd.wGameSite = comp.wCompNo
				AND comp.wStatus = 'A'
				AND comp.wHaveStaff = 1
		LEFT OUTER JOIN cteMainCompInvolve AS cteInvolve
			ON cteInvolve.wBPlayTranRID = ot.RowID
		LEFT JOIN cteBPlayInOut AS cteIO
			ON otd.RowID = cteIO.wBPlayTranDtlRID
		WHERE (
				otd.wAgentCodeIn = @pAgentCodeIn
				OR ISNULL(@pAgentCodeIn, '') = ''
				)
			AND (
				ot.wRefNo = @pBPlayTranRefNo
				OR ISNULL(@pBPlayTranRefNo, '') = ''
				)
		)
		,cteCnt
	AS (
		SELECT count(cd.RowID) AS wCnt
		FROM cteData cd
		)
	SELECT *
	FROM cteData cd
		,cteCnt cc
	ORDER BY 
		wUpdDt DESC OFFSET @pPageSize * (@pPageNum - 1) ROWS

	FETCH NEXT @pPageSize ROWS ONLY
END


GO

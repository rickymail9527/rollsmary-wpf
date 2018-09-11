
CREATE PROCEDURE [spq].[GetBPlayTranDtl] (
	/*
		版面 : B數, 電投

		exec [spq].[GetBPlayTranDtl] null,null,'','2014-10-28 15:51:01','2017-05-17 11:57:46.1747247',null,'',0,'','',20,1
	*/

	@pRowID BIGINT
	,@pAgentCodeIn VARCHAR(14)
	,@pBPlayTranRefNo VARCHAR(20)
	,@pStartDate DATETIME2
	,@pEndDate DATETIME2
	,@pSettleDate DATETIME2
	,@pStatusBPlay VARCHAR(5)
	,@pGameSite int
	,@pRollTranYearMth VARCHAR(6) --B數管理 - 新增'月結結算週期' (OP#69)
	,@pLineGrp NVARCHAR(10) --2017-05-17 R#30577 加上wLineGrp處理
	,@pPageSize INT = 20
	,@pPageNum INT = 1
	)
AS
BEGIN
	SET NOCOUNT ON;

	WITH cteBPlayTranSeqNo
	AS (
		SELECT wBPlayTranRID
			,MAX(wSeqNo) AS wLastSeqNo
			,SUM(wRolling) AS wRolling
			,SUM(wWinLoss) AS wWinLoss
		FROM dbo.eBPlayTranDtl
		WHERE (wStatusBPlay <> '9')
		GROUP BY wBPlayTranRID
		)
		,cteMainCompInvolve
	AS (
		SELECT DISTINCT wBPlayTranRID
		FROM dbo.eBPlayTranAgent AS eft
		)
		,cteBPlayInOut 
	AS (
		SELECT wBPlayTranDtlRID,SUM(wAmount) AS wTips FROM dbo.eBPlayTranDtlInOut GROUP BY wBPlayTranDtlRID
		)
		,cteData
	AS (
		SELECT DISTINCT otd.RowID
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
			,otd.wRollAmount
			,ot.wTelbSessionID
			,ts.wRollTranYearMth
			,ot.wTelebetRid
			,ot.wTelebetSessionID
			,ot.wExchangeCurrCode
			,ot.wIOURtnDigit
			,ot.wRollSource
		FROM dbo.eBPlayTran AS ot
		INNER JOIN dbo.eBPlayTranDtl AS otd
			ON ot.RowID = otd.wBPlayTranRID
		left JOIN eBPlayTranSettle AS ts
		    ON ot.RowID = ts.wBPlayTranRID
		LEFT OUTER JOIN cteBPlayTranSeqNo AS seq
			ON ot.RowID = seq.wBPlayTranRID
		LEFT OUTER JOIN dbo.eBPlayTranDtl AS otdLast
			ON ot.RowID = otdLast.wBPlayTranRID
				AND otdLast.wSeqNo = seq.wLastSeqNo
				AND otdLast.wStatusBPlay <> '9'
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
				otd.RowID = @pRowID
				OR ISNULL(@pRowID, '-1') = '-1'
				)
			AND (
				otd.wAgentCodeIn = @pAgentCodeIn
				OR ISNULL(@pAgentCodeIn, '') = ''
				)
			AND (
				ot.wRefNo = @pBPlayTranRefNo
				OR ISNULL(@pBPlayTranRefNo, '') = ''
				)
			AND (
				ot.wEndDate = @pSettleDate
				OR ISNULL(@pSettleDate, '') = ''
				)
			AND (
				otd.wStatusBPlay = @pStatusBPlay
				OR ISNULL(@pStatusBPlay, '') = ''
				)
			AND (
				otd.wGameSite = @pGameSite
				OR ISNULL(@pGameSite, '0') = '0'
				)
			AND (
				(ot.wCurDateTime BETWEEN @pStartDate AND @pEndDate)
				OR ISNULL(@pStartDate, '') = ''
				)
			AND (
			    (ts.wType = 'MTHCOMM' AND 
					ts.wRollTranYearMth = @pRollTranYearMth) 
				OR ISNULL(@pRollTranYearMth, '') = '')
			AND (
				@pLineGrp = '' OR @pLineGrp IN (ma.wLineGrp,ma.wViewGrp) --2017-05-17 R#30577 加上wLineGrp處理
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
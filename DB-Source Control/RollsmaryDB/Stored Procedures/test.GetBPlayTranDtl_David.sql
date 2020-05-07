SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [test].[GetBPlayTranDtl_David] (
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
	,@pCageCodeIn VARCHAR(14)
	,@pPageSize INT = 20
	,@pPageNum INT = 1
	)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sCageCodeIn VARCHAR(14)
	SET @sCageCodeIn = @pCageCodeIn

	;WITH cteAllBplayTran
	AS (
	   SELECT RowID, wCurrCode, wCountryCode, wCustomerRID, wCustCName, wCustExtID, wCustExtName, wRefNo, wCompCommRate, wCompDrinkRate,
	   wCompDiscountRebateRate, wEndDate, wCapLimit, wGuarantor, wExchangeStatus, wCapLimitAmt, wForeignType, wForeignCommRate,
	   wIsSecretPlay, wIsMaxIOU, wStoreLocal, wLocalFxRate, wMaxIOUHoldAmt, wBPlayType, wIsStoreLocal, wTelbSessionID, wTelebetRid,
	   wExchangeCurrCode, wIOURtnDigit, wRollSource, wIsDiffRate, wTelebetSessionID, wCurDateTime, wCageCodeIn, wAgentCodeIn
	   FROM dbo.eBPlayTran AS ebpt WITH (NOLOCK)
	   WHERE (
				ebpt.wRefNo = @pBPlayTranRefNo
				OR ISNULL(@pBPlayTranRefNo, '') = ''
				)
			AND (
				ebpt.wEndDate = @pSettleDate
				OR ISNULL(@pSettleDate, '') = ''
				)
			AND (
				ebpt.wCageCodeIn = @pCageCodeIn
				OR ISNULL(@pCageCodeIn,'') = ''
				)
			AND (
				(ebpt.wCurDateTime BETWEEN @pStartDate AND @pEndDate)
				OR ISNULL(@pStartDate, '') = ''
				)
	   UNION ALL
	   SELECT RowID, wCurrCode, wCountryCode, wCustomerRID, wCustCName, wCustExtID, wCustExtName, wRefNo, wCompCommRate, wCompDrinkRate,
	   wCompDiscountRebateRate, wEndDate, wCapLimit, wGuarantor, wExchangeStatus, wCapLimitAmt, wForeignType, wForeignCommRate,
	   wIsSecretPlay, wIsMaxIOU, wStoreLocal, wLocalFxRate, wMaxIOUHoldAmt, wBPlayType, wIsStoreLocal, wTelbSessionID, wTelebetRid,
	   wExchangeCurrCode, wIOURtnDigit, wRollSource, wIsDiffRate, wTelebetSessionID, wCurDateTime, wCageCodeIn, wAgentCodeIn 
	   FROM arch.vwBPlayTran AS vbpt WITH (NOLOCK)
	   WHERE (
				vbpt.wRefNo = @pBPlayTranRefNo
				OR ISNULL(@pBPlayTranRefNo, '') = ''
				)
			AND (
				vbpt.wEndDate = @pSettleDate
				OR ISNULL(@pSettleDate, '') = ''
				)
			AND (
				vbpt.wCageCodeIn = @pCageCodeIn
				OR ISNULL(@pCageCodeIn,'') = ''
				)
			AND (
				(vbpt.wCurDateTime BETWEEN @pStartDate AND @pEndDate)
				OR ISNULL(@pStartDate, '') = ''
				)
	)
	SELECT * INTO #sAllBplayTran FROM cteAllBplayTran;


	WITH cteAllBplayTranDtl
	AS (
	   SELECT RowID ,wBPlayTranRID ,wSeqNo ,wCompNo ,wCageCodeIn ,wCurDateTime,wDate ,wShift ,wGunterID,wPeriodCodeIn ,wGameSite,
	   wGameSiteTax,wAgentCodeIn,wRollTranNo,wCommType,wCommRate,wTableName,wPlayType,wRemark,wStatusPlace,wStatusBPlay,wStatusSMS,
	   wCapital,wCapitalTemp,wCapitalTempSMS,wCapitalCurrCode,wCapitalFxRate,wCustAmount,wCustCurrCode,wCustFxRate,wSettleCurrCode,
	   wAmount,wRolling,wWinLoss,wUpdBy,wUpdDt,wStartBy,wEndBy,wSendAgentSMS,wOpenBalance,wOpenBalanceRemark,wMainDailySeqNo,wGunterLogin,
	   wGunterPassword,wExternalAgentCodeName,wFollowStaff,wCapitalFxRateDiv,wCustFxRateDiv,wCapitalTempRemark,wCustToCompFxRate,wCustToCompFxRateDiv,
	   wCapitalToCompFxRate,wCapitalToCompFxRateDiv,wOnTableCapitalAmt,wChipCode,wDrinkRate,wDiscountRebateRate,wCapitalType,
	   wExpense,wCashOut,wCreditDay,wAirTicketRebate,wTableCheckOutAmt,wCustType,wAuthBy,wRollAmount
	   FROM dbo.eBPlayTranDtl AS ebptd WITH (NOLOCK)
	   WHERE (
				ebptd.RowID = @pRowID
				OR ISNULL(@pRowID, '-1') = '-1'
				)
			AND (
				ebptd.wAgentCodeIn = @pAgentCodeIn
				OR ISNULL(@pAgentCodeIn, '') = ''
				)
			AND (
				ebptd.wStatusBPlay = @pStatusBPlay
				OR ISNULL(@pStatusBPlay, '') = ''
				)
			AND (
				ebptd.wGameSite = @pGameSite
				OR ISNULL(@pGameSite, '0') = '0'
				)
	   UNION ALL
	   SELECT RowID ,wBPlayTranRID ,wSeqNo ,wCompNo ,wCageCodeIn ,wCurDateTime,wDate ,wShift ,wGunterID,wPeriodCodeIn ,wGameSite,
	   wGameSiteTax,wAgentCodeIn,wRollTranNo,wCommType,wCommRate,wTableName,wPlayType,wRemark,wStatusPlace,wStatusBPlay,wStatusSMS,
	   wCapital,wCapitalTemp,wCapitalTempSMS,wCapitalCurrCode,wCapitalFxRate,wCustAmount,wCustCurrCode,wCustFxRate,wSettleCurrCode,
	   wAmount,wRolling,wWinLoss,wUpdBy,wUpdDt,wStartBy,wEndBy,wSendAgentSMS,wOpenBalance,wOpenBalanceRemark,wMainDailySeqNo,wGunterLogin,
	   wGunterPassword,wExternalAgentCodeName,wFollowStaff,wCapitalFxRateDiv,wCustFxRateDiv,wCapitalTempRemark,wCustToCompFxRate,wCustToCompFxRateDiv,
	   wCapitalToCompFxRate,wCapitalToCompFxRateDiv,wOnTableCapitalAmt,wChipCode,wDrinkRate,wDiscountRebateRate,wCapitalType,
	   wExpense,wCashOut,wCreditDay,wAirTicketRebate,wTableCheckOutAmt,wCustType,wAuthBy,wRollAmount 
	   FROM arch.vwBPlayTranDtl AS vbptd WITH (NOLOCK)
	   WHERE (
				vbptd.RowID = @pRowID
				OR ISNULL(@pRowID, '-1') = '-1'
				)
			AND (
				vbptd.wAgentCodeIn = @pAgentCodeIn
				OR ISNULL(@pAgentCodeIn, '') = ''
				)
			AND (
				vbptd.wStatusBPlay = @pStatusBPlay
				OR ISNULL(@pStatusBPlay, '') = ''
				)
			AND (
				vbptd.wGameSite = @pGameSite
				OR ISNULL(@pGameSite, '0') = '0'
				)
	)
	SELECT * INTO #sAllBplayTranDtl FROM cteAllBplayTranDtl;

	WITH cteAllBPlayTranAgent
	 AS (
		SELECT ebpta.RowID, wBPlayTranRID FROM dbo.eBPlayTranAgent AS ebpta WITH (NOLOCK) INNER JOIN #sAllBplayTran bt ON bt.RowID = ebpta.wBPlayTranRID 
		UNION ALL
		SELECT vbpta.RowID, wBPlayTranRID FROM arch.vwBPlayTranAgent AS vbpta WITH (NOLOCK) INNER JOIN #sAllBplayTran bt ON bt.RowID = vbpta.wBPlayTranRID  
	 )
	 SELECT DISTINCT eft.wBPlayTranRID INTO #sMainCompInvolve
	 FROM cteAllBPlayTranAgent AS eft;

    WITH cteAllBPlayTranSettle
	AS (
	   SELECT ebpts.wBPlayTranRID, ebpts.wRollTranYearMth, ebpts.wType FROM dbo.eBPlayTranSettle AS ebpts WITH (INDEX(PK_eBPlayTranSettle)) 
	   UNION ALL
	   SELECT vbpts.wBPlayTranRID, vbpts.wRollTranYearMth, vbpts.wType FROM arch.vwBPlayTranSettle AS vbpts
	)
	SELECT * INTO #sAllBPlayTranSettle FROM cteAllBPlayTranSettle ts WHERE (
			    (ts.wType = 'MTHCOMM' AND 
					ts.wRollTranYearMth = @pRollTranYearMth) 
				OR ISNULL(@pRollTranYearMth, '') = '')
				GROUP BY ts.wBPlayTranRID,
					    ts.wRollTranYearMth,
					    ts.wType;

	WITH cteAllBplayTranDtl
	AS (
	   SELECT RowID, wBPlayTranRID, wSeqNo, wStatusBPlay, wCustCurrCode, wCapitalCurrCode, wCapital, wCustFxRate, wCapitalFxRate, wCommRate, wRolling, wWinLoss
	   FROM dbo.eBPlayTranDtl AS ebptd WITH (NOLOCK)
	   UNION ALL
	   SELECT RowID, wBPlayTranRID, wSeqNo, wStatusBPlay, wCustCurrCode, wCapitalCurrCode, wCapital, wCustFxRate, wCapitalFxRate, wCommRate, wRolling, wWinLoss
	   FROM arch.vwBPlayTranDtl AS vbptd WITH (NOLOCK)
	), 
	cteAllTelebetTranDtl AS (
		SELECT RowID, wCurDateTime, wBPlayRefNo FROM dbo.eTelebetTranDtl AS ettd WITH (nolock)
		UNION ALL
		SELECT RowID, wCurDateTime, wBPlayRefNo FROM arch.vwTelebetTranDtl AS vttd WITH (nolock)
	)
	,cteBPlayTranSeqNo
	AS (
		SELECT cabtd.wBPlayTranRID
			,MAX(cabtd.wSeqNo) AS wLastSeqNo
			,SUM(cabtd.wRolling) AS wRolling
			,SUM(cabtd.wWinLoss) AS wWinLoss
		FROM cteAllBplayTranDtl AS cabtd
		WHERE (cabtd.wStatusBPlay <> '9')
		GROUP BY cabtd.wBPlayTranRID
		)
	--,cteMainCompInvolve
	--AS (
	--	SELECT DISTINCT eft.wBPlayTranRID
	--	FROM cteAllBPlayTranAgent AS eft
	--	)
	,cteBPlayInOut 
	AS (
		SELECT wBPlayTranDtlRID,SUM(wAmount) AS wTips FROM dbo.eBPlayTranDtlInOut GROUP BY wBPlayTranDtlRID
		)
	,cteTelebetTranDtl
	AS (
		SELECT MAX(ettd.wCurDateTime) AS wLastDateTime, ettd.wBPlayRefNo FROM cteAllTelebetTranDtl ettd WHERE ettd.wBPlayRefNo <> '' GROUP BY ettd.wBPlayRefNo
		)
	,cteTelebetTranDtl_BPlay
	AS (
		  SELECT
			 ettd.RowID, ettd.wBPlayRefNo
		  FROM cteAllTelebetTranDtl ettd
		  INNER JOIN cteTelebetTranDtl cttd ON cttd.wBPlayRefNo = ettd.wBPlayRefNo
									    AND cttd.wLastDateTime = ettd.wCurDateTime
		  WHERE ettd.wBPlayRefNo <> ''
		  GROUP BY ettd.RowID,
				 ettd.wBPlayRefNo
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
			--,dbo.fnZeroThanOneElseValue(otdLast.wCustFxRate) / dbo.fnZeroThanOneElseValue(otd.wCustFxRateDiv) AS wLastSeqCustFxRate
			--,dbo.fnZeroThanOneElseValue(otdLast.wCapitalFxRate) / dbo.fnZeroThanOneElseValue(otd.wCapitalFxRateDiv) AS wLastSeqCapitalFxRate
			,ISNULL(otdLast.wCustFxRate, 1) / CASE WHEN ISNULL(otd.wCustFxRateDiv, 0) = 0 THEN 1 ELSE otd.wCustFxRateDiv END AS wLastSeqCustFxRate
			,ISNULL(otdLast.wCapitalFxRate, 1) / CASE WHEN ISNULL(otd.wCapitalFxRateDiv, 0) = 0 THEN 1 ELSE otd.wCapitalFxRateDiv END AS wLastSeqCapitalFxRate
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
			,ot.wIsDiffRate
			,ettd.RowID AS wTelebetTranDtlRowID
		FROM #sAllBplayTran AS ot
		INNER JOIN #sAllBplayTranDtl AS otd
			ON ot.RowID = otd.wBPlayTranRID
		left JOIN #sAllBPlayTranSettle AS ts
		    ON ot.RowID = ts.wBPlayTranRID
		LEFT OUTER JOIN cteBPlayTranSeqNo AS seq
			ON ot.RowID = seq.wBPlayTranRID
		LEFT OUTER JOIN cteAllBplayTranDtl AS otdLast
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
		LEFT OUTER JOIN #sMainCompInvolve AS cteInvolve
			ON cteInvolve.wBPlayTranRID = ot.RowID
		LEFT JOIN cteBPlayInOut AS cteIO
			ON otd.RowID = cteIO.wBPlayTranDtlRID
		LEFT JOIN cteTelebetTranDtl_BPlay ettd
			ON ot.wRefNo = ettd.wBPlayRefNo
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
				ot.wCageCodeIn = @pCageCodeIn
				OR ISNULL(@pCageCodeIn,'') = ''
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
		cd.wUpdDt DESC OFFSET @pPageSize * (@pPageNum - 1) ROWS
	 

	FETCH NEXT @pPageSize ROWS ONLY
	OPTION(Recompile)

	DROP TABLE #sAllBplayTran;
	DROP TABLE #sAllBplayTranDtl;
	DROP TABLE #sMainCompInvolve;
	DROP TABLE #sAllBPlayTranSettle;
END

GO

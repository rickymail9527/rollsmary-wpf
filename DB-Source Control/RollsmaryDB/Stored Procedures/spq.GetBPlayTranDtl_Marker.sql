SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetBPlayTranDtl_Marker] (
	/*
		版面 : B數, 電投

		exec [spq].[GetBPlayTranDtl] null,null,'BTA00909',null,null,null,null,0,'','','',20,1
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

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pStartDate)
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheBPlayTran VARCHAR(1);

	SET @sTable = 'eBPlayTran';
	SET @sDateTime = @pStartDate ;
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheBPlayTran OUTPUT; 		

	/*
	DECLARE @result TABLE  (
	RowID BIGINT NOT NULL ,
	wBPlayTranRID BIGINT NOT NULL ,
	wBPlayType VARCHAR(2) NULL ,
	wSeqNo INT NOT NULL ,
	wCompNo INT NOT NULL ,
	wCageCodeIn VARCHAR(14) NOT NULL ,
	wCurDateTime DATETIME2 NOT NULL ,
	wDate DATE NOT NULL ,
	wShift CHAR(1) NOT NULL ,
	wGunterID VARCHAR(30) NULL ,
	wPeriodCodeIn VARCHAR(14) NULL ,
	wGameSite INT NOT NULL ,
	wGameSiteTax NUMERIC(18, 4) NOT NULL ,
	wAgentCodeIn VARCHAR(14) NOT NULL ,
	wRollTranNo VARCHAR(14) NOT NULL ,
	wCommType VARCHAR(5) NOT NULL ,
	wCommRate NUMERIC(18, 4) NOT NULL ,
	wTableName NVARCHAR(50) NOT NULL ,
	wPlayType VARCHAR(10) NOT NULL ,
	wRemark NVARCHAR(1000) NOT NULL ,
	wStatusPlace VARCHAR(5) NOT NULL ,
	wStatusBPlay VARCHAR(5) NOT NULL ,
	wStatusSMS VARCHAR(5) NOT NULL ,
	wCapital NUMERIC(18, 4) NOT NULL ,
	wCapitalTemp NUMERIC(18, 4) NULL ,
	wCapitalTempSMS NUMERIC(18, 4) NULL ,
	wCapitalCurrCode VARCHAR(3) NOT NULL ,
	wCapitalFxRate NUMERIC NOT NULL ,
	wCustAmount NUMERIC(18, 4) NULL ,
	wCustCurrCode VARCHAR(3) NOT NULL ,
	wCustFxRate NUMERIC(12, 6) NOT NULL ,
	wSettleCurrCode VARCHAR(3) NULL ,
	wAmount NUMERIC(18, 4) NOT NULL ,
	wRolling NUMERIC(18, 4) NOT NULL ,
	wWinLoss NUMERIC(18, 4) NOT NULL ,
	wUpdBy BIGINT NOT NULL ,
	wUpdDt DATETIME2 NOT NULL ,
	wStartBy BIGINT NULL ,
	wEndBy BIGINT NULL ,
	wSendAgentSMS VARCHAR(1) NOT NULL ,
	wOpenBalance NUMERIC(18, 4) NULL ,
	wOpenBalanceRemark NVARCHAR(500) NULL ,
	wMainDailySeqNo INT NULL ,
	wGunterLogin VARCHAR(30) NULL ,
	wGunterPassword VARCHAR(30) NULL ,
	wExternalAgentCodeName NVARCHAR(100) NULL ,
	wFollowStaff NVARCHAR(100) NULL ,
	wCapitalFxRateDiv NUMERIC(12, 6) NULL ,
	wCustFxRateDiv NUMERIC(12, 6) NULL ,
	wCapitalTempRemark NVARCHAR(100) NULL ,
	wCustToCompFxRate NUMERIC(12, 6) NULL ,
	wCustToCompFxRateDiv NUMERIC(12, 6) NULL ,
	wCapitalToCompFxRate NUMERIC(12, 6) NULL ,
	wCapitalToCompFxRateDiv NUMERIC(12, 6) NULL ,
	wOnTableCapitalAmt NUMERIC(18, 4) NULL ,
	wChipCode VARCHAR(10) NULL ,
	wAgentCode NVARCHAR(100) NULL ,
	wAgentCode_Display NVARCHAR(100) NULL ,
	wAgentCName NVARCHAR(100) NULL ,
	wUpdByCName NVARCHAR(100) NULL ,
	wUpdEName NVARCHAR(100) NULL ,
	wStartByCName NVARCHAR(100) NULL ,
	wEndByCName NVARCHAR(100) NULL ,
	wCurrCode VARCHAR(3) NULL ,
	wCountryCode VARCHAR(10) NULL ,
	wCustomerRID BIGINT NULL ,
	wCustCName NVARCHAR(50) NULL ,
	wCustExtID VARCHAR(50) NULL ,
	wCustExtName NVARCHAR(50) NULL ,
	wCustomerName_Mix NVARCHAR(50) NULL ,
	wTotalCurRolling NUMERIC(18, 4) NULL ,
	wTotalCurWinLoss NUMERIC(18, 4) NULL ,
	wLastSeqCapital NUMERIC(18, 4) NOT NULL ,
	wLastSeqCustCurrency VARCHAR(3) NOT NULL ,
	wLastSeqCapitalCurrency VARCHAR(50) NOT NULL ,
	wLastSeqCustFxRate NUMERIC(18, 4) NULL ,
	wLastSeqCapitalFxRate NUMERIC(18, 4) NULL ,
	wLastSeqCommRate NUMERIC(18, 4) NOT NULL ,
	wLastSeqCustCurrencyCName NVARCHAR(20) NULL ,
	wLastSeqCapitalCurrencyCName NVARCHAR(20) NULL ,
	wRefNo VARCHAR(20) NULL ,
	wCompCommRate NUMERIC(18, 4) NULL ,
	wCompDrinkRate NUMERIC(18, 4) NULL ,
	wCompDiscountRebateRate NUMERIC(18, 4) NULL ,
	wEndDate DATE NULL ,
	wLastSeqNo INT NOT NULL,
	wGameSiteName NVARCHAR(30) NULL ,
	wHaveStaff SMALLINT NOT NULL,
	wIsAdminMode VARCHAR(1) NULL ,
	wDrinkRate NUMERIC(18, 4) NOT NULL ,
	wDiscountRebateRate NUMERIC(18, 4) NOT NULL ,
	wAddCustType VARCHAR(1) NULL ,
	wCapitalType VARCHAR(15) NULL ,
	wExpense NUMERIC(18, 4) NOT NULL ,
	wCashOut NUMERIC(18, 4) NOT NULL ,
	wCreditDay NUMERIC(18, 4) NOT NULL ,
	wAirTicketRebate NUMERIC(18, 4) NOT NULL ,
	wTableCheckOutAmt NUMERIC(18, 4) NULL ,
	wCustType CHAR(1) NULL ,
	wCapLimit CHAR(1) NULL ,
	wGuarantor NVARCHAR(50) NULL ,
	wExchangeStatus CHAR(1) NULL ,
	wCapLimitAmt NUMERIC(18, 4) NULL,
	wForeignType CHAR(1) NULL ,
	wForeignCommRate NUMERIC(18, 4) NULL ,
	wIsSecretPlay CHAR(1) NOT NULL ,
	wIsMaxIOU CHAR(1) NULL ,
	wStoreLocal NUMERIC(18, 4) NULL ,
	wLocalFxRate NUMERIC(12, 6) NULL ,
	wMaxIOUHoldAmt NUMERIC(18, 4) NOT NULL ,
	wIsStoreLocal CHAR(1) NULL ,
	wLastBPlayTranDtlRID BIGINT NOT NULL ,
	wAuthBy BIGINT NULL ,
	wTips NUMERIC(18, 4) NULL,
	wBPlayCashAmt NUMERIC(18,4) NULL,
	wRollAmount NUMERIC NOT NULL ,
	wTelbSessionID VARCHAR(35) NULL ,
	wRollTranYearMth VARCHAR(35) NULL ,
	wTelebetRid BIGINT NULL ,
	wTelebetSessionID BIGINT NULL ,
	wExchangeCurrCode VARCHAR(3) NOT NULL ,
	wIOURtnDigit INT NOT NULL ,
	wRollSource VARCHAR(15) NOT NULL ,
	wIsDiffRate CHAR(1) NOT NULL,
	wTelebetTranDtlRowID BIGINT NULL,
	wRateType CHAR(1) NOT NULL ,
	wSourceCurrCode VARCHAR(3) NOT NULL,
	wCnt INT NULL,
	wRewardCommRate NUMERIC(18, 4) NOT NULL,
	wIsTelebetTranV3  VARCHAR(1) NOT NULL
    );

	SELECT * FROM @result;
	RETURN;

	--*/
	
	CREATE TABLE #sBPlayTran (
		RowID BIGINT NOT NULL ,
		wBPlayTranRID BIGINT NOT NULL ,
		wBPlayType VARCHAR(2) NULL ,
		wSeqNo INT NOT NULL ,
		wCompNo INT NOT NULL ,
		wCageCodeIn VARCHAR(14) NOT NULL ,
		wCurDateTime DATETIME2 NOT NULL ,
		wDate DATE NOT NULL ,
		wShift CHAR(1) NOT NULL ,
		wGunterID VARCHAR(30) NULL ,
		wPeriodCodeIn VARCHAR(14) NULL ,
		wGameSite INT NOT NULL ,
		wGameSiteTax NUMERIC(18, 4) NOT NULL ,
		wAgentCodeIn VARCHAR(14) NOT NULL ,
		wRollTranNo VARCHAR(14) NOT NULL ,
		wCommType VARCHAR(5) NOT NULL ,
		wCommRate NUMERIC(18, 4) NOT NULL ,
		wTableName NVARCHAR(50) NOT NULL ,
		wPlayType VARCHAR(10) NOT NULL ,
		wRemark NVARCHAR(1000) NOT NULL ,
		wStatusPlace VARCHAR(5) NOT NULL ,
		wStatusBPlay VARCHAR(5) NOT NULL ,
		wStatusSMS VARCHAR(5) NOT NULL ,
		wCapital NUMERIC(18, 4) NOT NULL ,
		wCapitalTemp NUMERIC(18, 4) NULL ,
		wCapitalTempSMS NUMERIC(18, 4) NULL ,
		wCapitalCurrCode VARCHAR(3) NOT NULL ,
		wCapitalFxRate NUMERIC NOT NULL ,
		wCustAmount NUMERIC(18, 4) NULL ,
		wCustCurrCode VARCHAR(3) NOT NULL ,
		wCustFxRate NUMERIC(12, 6) NOT NULL ,
		wSettleCurrCode VARCHAR(3) NULL ,
		wAmount NUMERIC(18, 4) NOT NULL ,
		wRolling NUMERIC(18, 4) NOT NULL ,
		wWinLoss NUMERIC(18, 4) NOT NULL ,
		wUpdBy BIGINT NOT NULL ,
		wUpdDt DATETIME2 NOT NULL ,
		wStartBy BIGINT NULL ,
		wEndBy BIGINT NULL ,
		wSendAgentSMS VARCHAR(1) NOT NULL ,
		wOpenBalance NUMERIC(18, 4) NULL ,
		wOpenBalanceRemark NVARCHAR(500) NULL ,
		wMainDailySeqNo INT NULL ,
		wGunterLogin VARCHAR(30) NULL ,
		wGunterPassword VARCHAR(30) NULL ,
		wExternalAgentCodeName NVARCHAR(100) NULL ,
		wFollowStaff NVARCHAR(100) NULL ,
		wCapitalFxRateDiv NUMERIC(12, 6) NULL ,
		wCustFxRateDiv NUMERIC(12, 6) NULL ,
		wCapitalTempRemark NVARCHAR(100) NULL ,
		wCustToCompFxRate NUMERIC(12, 6) NULL ,
		wCustToCompFxRateDiv NUMERIC(12, 6) NULL ,
		wCapitalToCompFxRate NUMERIC(12, 6) NULL ,
		wCapitalToCompFxRateDiv NUMERIC(12, 6) NULL ,
		wOnTableCapitalAmt NUMERIC(18, 4) NULL ,
		wChipCode VARCHAR(10) NULL ,
		wAgentCode NVARCHAR(100) NULL ,
		wAgentCode_Display NVARCHAR(100) NULL ,
		wAgentCName NVARCHAR(100) NULL ,
		wCurrCode VARCHAR(3) NULL ,
		wCountryCode VARCHAR(10) NULL ,
		wCustomerRID BIGINT NULL ,
		wCustExtID VARCHAR(50) NULL ,
		wCustExtName NVARCHAR(50) NULL ,
		wRefNo VARCHAR(20) NULL ,
		wCompCommRate NUMERIC(18, 4) NULL ,
		wCompDrinkRate NUMERIC(18, 4) NULL ,
		wCompDiscountRebateRate NUMERIC(18, 4) NULL ,
		wEndDate DATE NULL ,
		wIsAdminMode VARCHAR(1) NULL ,
		wDrinkRate NUMERIC(18, 4) NOT NULL ,
		wDiscountRebateRate NUMERIC(18, 4) NOT NULL ,
		wAddCustType VARCHAR(1) NULL ,
		wCapitalType VARCHAR(15) NULL ,
		wExpense NUMERIC(18, 4) NOT NULL ,
		wCashOut NUMERIC(18, 4) NOT NULL ,
		wCreditDay NUMERIC(18, 4) NOT NULL ,
		wAirTicketRebate NUMERIC(18, 4) NOT NULL ,
		wTableCheckOutAmt NUMERIC(18, 4) NULL ,
		wCustType CHAR(1) NULL ,
		wCapLimit CHAR(1) NULL ,
		wGuarantor NVARCHAR(50) NULL ,
		wExchangeStatus CHAR(1) NULL ,
		wCapLimitAmt NUMERIC(18, 4) NULL ,
		wForeignType CHAR(1) NULL ,
		wForeignCommRate NUMERIC(18, 4) NULL ,
		wIsSecretPlay CHAR(1) NULL ,
		wIsMaxIOU CHAR(1) NULL ,
		wStoreLocal NUMERIC(18, 4) NULL ,
		wLocalFxRate NUMERIC(12, 6) NULL ,
		wMaxIOUHoldAmt NUMERIC(18, 4) NOT NULL ,
		wIsStoreLocal CHAR(1) NULL ,
		wAuthBy BIGINT NULL ,
		wRollAmount NUMERIC NOT NULL ,
		wTelbSessionID VARCHAR(35) NULL ,
		wTelebetRid BIGINT NULL ,
		wTelebetSessionID BIGINT NULL ,
		wExchangeCurrCode VARCHAR(3) NOT NULL ,
		wIOURtnDigit INT NOT NULL ,
		wRollSource VARCHAR(15) NOT NULL ,
		wIsDiffRate CHAR(1) NOT NULL,
		wCustCName NVARCHAR(50),
		wRateType CHAR(1) NOT NULL ,
		wSourceCurrCode vARCHAR(3) NOT NULL,
		wRewardCommRate NUMERIC(18, 4) NOT NULL 
    );

	---------------------------------------
	DECLARE @sCageCodeIn VARCHAR(14)
	SET @sCageCodeIn = @pCageCodeIn

	-- Current Data
	;With cteBPlayTran
	AS (
		SELECT otd.RowID, otd.wBPlayTranRID, ot.wBPlayType, otd.wSeqNo, otd.wCompNo, otd.wCageCodeIn, otd.wCurDateTime, otd.wDate, otd.wShift, otd.wGunterID,
				otd.wPeriodCodeIn, otd.wGameSite, otd.wGameSiteTax, otd.wAgentCodeIn, otd.wRollTranNo, otd.wCommType, otd.wCommRate, otd.wTableName,
				otd.wPlayType, otd.wRemark, otd.wStatusPlace, otd.wStatusBPlay, otd.wStatusSMS, otd.wCapital, otd.wCapitalTemp, otd.wCapitalTempSMS,
				otd.wCapitalCurrCode, otd.wCapitalFxRate, otd.wCustAmount, otd.wCustCurrCode, otd.wCustFxRate, otd.wSettleCurrCode, otd.wAmount, otd.wRolling,
				otd.wWinLoss, otd.wUpdBy, otd.wUpdDt, otd.wStartBy, otd.wEndBy, otd.wSendAgentSMS, otd.wOpenBalance, otd.wOpenBalanceRemark, otd.wMainDailySeqNo,
				otd.wGunterLogin, otd.wGunterPassword, otd.wExternalAgentCodeName, otd.wFollowStaff, otd.wCapitalFxRateDiv, otd.wCustFxRateDiv,
				otd.wCapitalTempRemark, otd.wCustToCompFxRate, otd.wCustToCompFxRateDiv, otd.wCapitalToCompFxRate, otd.wCapitalToCompFxRateDiv,
				otd.wOnTableCapitalAmt, otd.wChipCode, ISNULL(ma.wAgentCode, otd.wExternalAgentCodeName) AS wAgentCode,
				ISNULL(ma.wAgentCode_Display, otd.wExternalAgentCodeName) AS wAgentCode_Display, ISNULL(ma.wCName, otd.wExternalAgentCodeName) AS wAgentCName,			
				ot.wCurrCode, ot.wCountryCode, ot.wCustomerRID, ot.wCustExtID, ot.wCustExtName, ot.wRefNo, ot.wCompCommRate, ot.wCompDrinkRate,
				ot.wCompDiscountRebateRate, ot.wEndDate, 'N' AS wIsAdminMode, otd.wDrinkRate, otd.wDiscountRebateRate, 'N' AS wAddCustType, otd.wCapitalType,
				otd.wExpense, otd.wCashOut, otd.wCreditDay, otd.wAirTicketRebate, otd.wTableCheckOutAmt, otd.wCustType, ot.wCapLimit, ot.wGuarantor,
				ISNULL(ot.wExchangeStatus, 'N') AS wExchangeStatus, ISNULL(ot.wCapLimitAmt, 0) AS wCapLimitAmt, ot.wForeignType, ot.wForeignCommRate,
				ISNULL(ot.wIsSecretPlay, 'N') AS wIsSecretPlay, ISNULL(ot.wIsMaxIOU, 'N') AS wIsMaxIOU, ISNULL(ot.wStoreLocal, 0) AS wStoreLocal,
				ISNULL(ot.wLocalFxRate, 0) AS wLocalFxRate, ISNULL(ot.wMaxIOUHoldAmt, 0) AS wMaxIOUHoldAmt, ISNULL(ot.wIsStoreLocal, 'N') AS wIsStoreLocal,
				otd.wAuthBy, otd.wRollAmount, ot.wTelbSessionID, ot.wTelebetRid, ot.wTelebetSessionID, ot.wExchangeCurrCode, ot.wIOURtnDigit, ot.wRollSource,
				ot.wIsDiffRate, ot.wCustCName, ot.wRateType, ot.wSourceCurrCode, ot.wRewardCommRate
			FROM eBPlayTran AS ot WITH (NOLOCK)
				INNER JOIN eBPlayTranDtl AS otd WITH (NOLOCK) ON ot.RowID = otd.wBPlayTranRID
				LEFT OUTER JOIN dbo.mAgent AS ma WITH (NOLOCK) ON otd.wAgentCodeIn = ma.wAgentCodeIn
			WHERE ( otd.RowID = @pRowID
					OR ISNULL(@pRowID, '-1') = '-1'
					)
				AND ( otd.wAgentCodeIn = @pAgentCodeIn
						OR ISNULL(@pAgentCodeIn, '') = ''
					)
				AND ( ot.wRefNo = @pBPlayTranRefNo
						OR ISNULL(@pBPlayTranRefNo, '') = ''
					)
				AND ( ot.wEndDate = @pSettleDate
						OR ISNULL(@pSettleDate, '') = ''
					)
				AND ( otd.wStatusBPlay = @pStatusBPlay
						OR ISNULL(@pStatusBPlay, '') = ''
					)
				AND ( otd.wGameSite = @pGameSite
						OR ISNULL(@pGameSite, '0') = '0'
					)
				AND ( ot.wCageCodeIn = @pCageCodeIn
						OR ISNULL(@pCageCodeIn, '') = ''
					)
				AND ( ( ot.wCurDateTime BETWEEN @pStartDate AND @pEndDate )
						OR ISNULL(@pStartDate, '') = ''
					)
				AND ( @pLineGrp = ''
						OR @pLineGrp IN ( ma.wLineGrp, ma.wViewGrp ) --2017-05-17 R#30577 加上wLineGrp處理
					)  
		UNION ALL
		SELECT otd.RowID, otd.wBPlayTranRID, ot.wBPlayType, otd.wSeqNo, otd.wCompNo, otd.wCageCodeIn, otd.wCurDateTime, otd.wDate, otd.wShift, otd.wGunterID,
				otd.wPeriodCodeIn, otd.wGameSite, otd.wGameSiteTax, otd.wAgentCodeIn, otd.wRollTranNo, otd.wCommType, otd.wCommRate, otd.wTableName,
				otd.wPlayType, otd.wRemark, otd.wStatusPlace, otd.wStatusBPlay, otd.wStatusSMS, otd.wCapital, otd.wCapitalTemp, otd.wCapitalTempSMS,
				otd.wCapitalCurrCode, otd.wCapitalFxRate, otd.wCustAmount, otd.wCustCurrCode, otd.wCustFxRate, otd.wSettleCurrCode, otd.wAmount, otd.wRolling,
				otd.wWinLoss, otd.wUpdBy, otd.wUpdDt, otd.wStartBy, otd.wEndBy, otd.wSendAgentSMS, otd.wOpenBalance, otd.wOpenBalanceRemark, otd.wMainDailySeqNo,
				otd.wGunterLogin, otd.wGunterPassword, otd.wExternalAgentCodeName, otd.wFollowStaff, otd.wCapitalFxRateDiv, otd.wCustFxRateDiv,
				otd.wCapitalTempRemark, otd.wCustToCompFxRate, otd.wCustToCompFxRateDiv, otd.wCapitalToCompFxRate, otd.wCapitalToCompFxRateDiv,
				otd.wOnTableCapitalAmt, otd.wChipCode, ISNULL(ma.wAgentCode, otd.wExternalAgentCodeName) AS wAgentCode,
				ISNULL(ma.wAgentCode_Display, otd.wExternalAgentCodeName) AS wAgentCode_Display, ISNULL(ma.wCName, otd.wExternalAgentCodeName) AS wAgentCName,
				ot.wCurrCode, ot.wCountryCode, ot.wCustomerRID, ot.wCustExtID, ot.wCustExtName, ot.wRefNo, ot.wCompCommRate, ot.wCompDrinkRate,
				ot.wCompDiscountRebateRate, ot.wEndDate, 'N' AS wIsAdminMode, otd.wDrinkRate, otd.wDiscountRebateRate, 'N' AS wAddCustType, otd.wCapitalType,
				otd.wExpense, otd.wCashOut, otd.wCreditDay, otd.wAirTicketRebate, otd.wTableCheckOutAmt, otd.wCustType, ot.wCapLimit, ot.wGuarantor,
				ISNULL(ot.wExchangeStatus, 'N') AS wExchangeStatus, ISNULL(ot.wCapLimitAmt, 0) AS wCapLimitAmt, ot.wForeignType, ot.wForeignCommRate,
				ISNULL(ot.wIsSecretPlay, 'N') AS wIsSecretPlay, ISNULL(ot.wIsMaxIOU, 'N') AS wIsMaxIOU, ISNULL(ot.wStoreLocal, 0) AS wStoreLocal,
				ISNULL(ot.wLocalFxRate, 0) AS wLocalFxRate, ISNULL(ot.wMaxIOUHoldAmt, 0) AS wMaxIOUHoldAmt, ISNULL(ot.wIsStoreLocal, 'N') AS wIsStoreLocal,
				otd.wAuthBy, otd.wRollAmount, ot.wTelbSessionID, ot.wTelebetRid, ot.wTelebetSessionID, ot.wExchangeCurrCode, ot.wIOURtnDigit, ot.wRollSource,
				ot.wIsDiffRate, ot.wCustCName, ot.wRateType, ot.wSourceCurrCode, ot.wRewardCommRate
			FROM arch.vwBPlayTran AS ot WITH (NOLOCK)
				INNER JOIN arch.vwBPlayTranDtl AS otd WITH (NOLOCK) ON @sUseArcheBPlayTran = 'Y' AND ot.RowID = otd.wBPlayTranRID
				LEFT OUTER JOIN dbo.mAgent AS ma WITH (NOLOCK) ON otd.wAgentCodeIn = ma.wAgentCodeIn
			WHERE  ( otd.RowID = @pRowID
					OR ISNULL(@pRowID, '-1') = '-1'
					)
				AND ( otd.wAgentCodeIn = @pAgentCodeIn
						OR ISNULL(@pAgentCodeIn, '') = ''
					)
				AND ( ot.wRefNo = @pBPlayTranRefNo
						OR ISNULL(@pBPlayTranRefNo, '') = ''
					)
				AND ( ot.wEndDate = @pSettleDate
						OR ISNULL(@pSettleDate, '') = ''
					)
				AND ( otd.wStatusBPlay = @pStatusBPlay
						OR ISNULL(@pStatusBPlay, '') = ''
					)
				AND ( otd.wGameSite = @pGameSite
						OR ISNULL(@pGameSite, '0') = '0'
					)
				AND ( ot.wCageCodeIn = @pCageCodeIn
						OR ISNULL(@pCageCodeIn, '') = ''
					)
				AND ( ( ot.wCurDateTime BETWEEN @pStartDate AND @pEndDate )
						OR ISNULL(@pStartDate, '') = ''
					)
				AND ( @pLineGrp = ''
						OR @pLineGrp IN ( ma.wLineGrp, ma.wViewGrp ) --2017-05-17 R#30577 加上wLineGrp處理
					)  
	)
	INSERT INTO #sBPlayTran	
		(RowID, wBPlayTranRID, wBPlayType, wSeqNo, wCompNo, wCageCodeIn, wCurDateTime, wDate, wShift, wGunterID, wPeriodCodeIn, wGameSite, wGameSiteTax,
           wAgentCodeIn, wRollTranNo, wCommType, wCommRate, wTableName, wPlayType, wRemark, wStatusPlace, wStatusBPlay, wStatusSMS, wCapital, wCapitalTemp,
           wCapitalTempSMS, wCapitalCurrCode, wCapitalFxRate, wCustAmount, wCustCurrCode, wCustFxRate, wSettleCurrCode, wAmount, wRolling, wWinLoss, wUpdBy, wUpdDt,
           wStartBy, wEndBy, wSendAgentSMS, wOpenBalance, wOpenBalanceRemark, wMainDailySeqNo, wGunterLogin, wGunterPassword, wExternalAgentCodeName, wFollowStaff,
           wCapitalFxRateDiv, wCustFxRateDiv, wCapitalTempRemark, wCustToCompFxRate, wCustToCompFxRateDiv, wCapitalToCompFxRate, wCapitalToCompFxRateDiv,
           wOnTableCapitalAmt, wChipCode, wAgentCode, wAgentCode_Display, wAgentCName, wCurrCode, wCountryCode, wCustomerRID, wCustExtID, wCustExtName, wRefNo,
           wCompCommRate, wCompDrinkRate, wCompDiscountRebateRate, wEndDate, wIsAdminMode, wDrinkRate, wDiscountRebateRate, wAddCustType, wCapitalType, wExpense,
           wCashOut, wCreditDay, wAirTicketRebate, wTableCheckOutAmt, wCustType, wCapLimit, wGuarantor, wExchangeStatus, wCapLimitAmt, wForeignType,
           wForeignCommRate, wIsSecretPlay, wIsMaxIOU, wStoreLocal, wLocalFxRate, wMaxIOUHoldAmt, wIsStoreLocal, wAuthBy, wRollAmount, wTelbSessionID, wTelebetRid,
           wTelebetSessionID, wExchangeCurrCode, wIOURtnDigit, wRollSource, wIsDiffRate, wCustCName, wRateType, wSourceCurrCode, wRewardCommRate
		   )			
    SELECT * FROM cteBPlayTran

	---------------------------------------
	;WITH cteBPlayRID 
	AS (
		SELECT DISTINCT wBPlayTranRID FROM #sBPlayTran
		)	
	,cteBPlayDtlRID
	AS (
		SELECT DISTINCT RowID AS wBPlayTranDtlRID FROM #sBPlayTran
		)	
	,cteBPlayRefNo 
	AS (
		SELECT DISTINCT wRefNo FROM #sBPlayTran
		)	
	,cteAllBPlayTranAgent
	AS (
		SELECT 
				ebpta.RowID, ebpta.wBPlayTranRID 
			FROM dbo.eBPlayTranAgent AS ebpta WITH (NOLOCK)
			INNER JOIN cteBPlayRID br ON ebpta.wBPlayTranRID = br.wBPlayTranRID
		UNION ALL
		SELECT 
				vbpta.RowID, vbpta.wBPlayTranRID 
			FROM arch.vwBPlayTranAgent AS vbpta WITH (NOLOCK)
			INNER JOIN cteBPlayRID br ON vbpta.wBPlayTranRID = br.wBPlayTranRID
		)
	,cteAllTelebetTranDtl 
	AS (
		SELECT 
				RowID, wCurDateTime, wBPlayRefNo 
			FROM dbo.eTelebetTranDtl AS ettd WITH (nolock)
			INNER JOIN cteBPlayRefNo br ON ettd.wBPlayRefNo = br.wRefNo
		UNION ALL
		SELECT 
				RowID, wCurDateTime, wBPlayRefNo 
			FROM arch.vwTelebetTranDtl AS vttd WITH (nolock)
			INNER JOIN cteBPlayRefNo br ON vttd.wBPlayRefNo = br.wRefNo
		)
	,cteBPlayTranSeqNo
	AS (
		SELECT cabtd.wBPlayTranRID
			,MAX(cabtd.wSeqNo) AS wLastSeqNo
			,SUM(cabtd.wRolling) AS wRolling
			,SUM(cabtd.wWinLoss) AS wWinLoss
		FROM #sBPlayTran AS cabtd
		WHERE (cabtd.wStatusBPlay <> '9')
		GROUP BY cabtd.wBPlayTranRID
		)
	,cteMainCompInvolve
	AS (
		SELECT DISTINCT eft.wBPlayTranRID
		FROM cteAllBPlayTranAgent AS eft
		)
	,cteBPlayTipsInOut 
	AS (
		SELECT 
			bio.wBPlayTranDtlRID, SUM(bio.wAmount) AS wTips 
		FROM dbo.eBPlayTranDtlInOut bio
		INNER JOIN cteBPlayDtlRID bdr ON bio.wBPlayTranDtlRID = bdr.wBPlayTranDtlRID
		WHERE bio.wInOutType = 'TIPS'
		GROUP BY bio.wBPlayTranDtlRID
		)
	,cteBPlayCashInOut AS ( -- 2018-12-28：OP#4997，加多一種類型“取現”
		SELECT 
			bio.wBPlayTranDtlRID, SUM(bio.wAmount) AS wTotalAmt 
		FROM dbo.eBPlayTranDtlInOut bio
		INNER JOIN cteBPlayDtlRID bdr ON bio.wBPlayTranDtlRID = bdr.wBPlayTranDtlRID
		WHERE bio.wInOutType = 'CASH'
		GROUP BY bio.wBPlayTranDtlRID
		)
	,cteTelebetTranDtl
	AS (
		SELECT MAX(ettd.wCurDateTime) AS wLastDateTime, ettd.wBPlayRefNo FROM cteAllTelebetTranDtl ettd WHERE ettd.wBPlayRefNo <> '' GROUP BY ettd.wBPlayRefNo
		)
	,cteTelebetTranDtl_BPlay
	AS (
		SELECT ettd.RowID, ettd.wBPlayRefNo FROM cteAllTelebetTranDtl ettd INNER JOIN cteTelebetTranDtl cttd ON cttd.wBPlayRefNo = ettd.wBPlayRefNo AND cttd.wLastDateTime = ettd.wCurDateTime WHERE ettd.wBPlayRefNo <> '' 
		)
	, cteAllBPlayTranSettle
	AS (
		SELECT 
				ebpts.wBPlayTranRID, ebpts.wRollTranYearMth, ebpts.wType 
			FROM dbo.eBPlayTranSettle AS ebpts
			INNER JOIN cteBPlayRID br ON ebpts.wBPlayTranRID = br.wBPlayTranRID
			WHERE  ((ebpts.wType = 'MTHCOMM' AND ebpts.wRollTranYearMth = @pRollTranYearMth) 
					OR ISNULL(@pRollTranYearMth, '') = '')
		UNION ALL
		SELECT 
				vbpts.wBPlayTranRID, vbpts.wRollTranYearMth, vbpts.wType 
			FROM arch.vwBPlayTranSettle AS vbpts
			INNER JOIN cteBPlayRID br ON vbpts.wBPlayTranRID = br.wBPlayTranRID
			WHERE  ((vbpts.wType = 'MTHCOMM' AND vbpts.wRollTranYearMth = @pRollTranYearMth) 
					OR ISNULL(@pRollTranYearMth, '') = '')
		)
	,cteData
	AS (
		SELECT DISTINCT otd.RowID
			,otd.wBPlayTranRID
			,otd.wBPlayType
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
			,otd.wAgentCode
			,otd.wAgentCode_Display
			,otd.wAgentCName
			,p.wCName AS wUpdByCName
			,p.wName AS wUpdEName
			,pS.wCName AS wStartByCName
			,pE.wCName AS wEndByCName
			,otd.wCurrCode
			,otd.wCountryCode
			,otd.wCustomerRID
			,ISNULL(c.wCustCName, otd.wCustCName) AS wCustCName
			,otd.wCustExtID
			,otd.wCustExtName
			,(CASE WHEN isnull(otd.wCustExtID, '') <> '' THEN otd.wCustExtName ELSE ISNULL(c.wCustCName, otd.wCustCName) END) AS wCustomerName_Mix
			,ISNULL(seq.wRolling, 0) AS wTotalCurRolling
			,ISNULL(seq.wWinLoss, 0) AS wTotalCurWinLoss
			,ISNULL(otdLast.wCapital,0) AS wLastSeqCapital
			,ISNULL(otdLast.wCustCurrCode,'') AS wLastSeqCustCurrency
			,ISNULL(otdLast.wCapitalCurrCode,'') AS wLastSeqCapitalCurrency
			--,dbo.fnZeroThanOneElseValue(otdLast.wCustFxRate) / dbo.fnZeroThanOneElseValue(otd.wCustFxRateDiv) AS wLastSeqCustFxRate
			--,dbo.fnZeroThanOneElseValue(otdLast.wCapitalFxRate) / dbo.fnZeroThanOneElseValue(otd.wCapitalFxRateDiv) AS wLastSeqCapitalFxRate
			,ISNULL(otdLast.wCustFxRate, 1) / CASE WHEN ISNULL(otd.wCustFxRateDiv, 0) = 0 THEN 1 ELSE otd.wCustFxRateDiv END AS wLastSeqCustFxRate
			,ISNULL(otdLast.wCapitalFxRate, 1) / CASE WHEN ISNULL(otd.wCapitalFxRateDiv, 0) = 0 THEN 1 ELSE otd.wCapitalFxRateDiv END AS wLastSeqCapitalFxRate
			,ISNULL(otdLast.wCommRate,0) AS wLastSeqCommRate
			,ISNULL(curCust.wCName,'') AS wLastSeqCustCurrencyCName
			,ISNULL(curCap.wCName,'') AS wLastSeqCapitalCurrencyCName
			,otd.wRefNo
			,otd.wCompCommRate
			,otd.wCompDrinkRate
			,otd.wCompDiscountRebateRate
			,otd.wEndDate
			,ISNULL(seq.wLastSeqNo,0) AS wLastSeqNo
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
			,otd.wCapLimit
			,otd.wGuarantor
			,ISNULL(otd.wExchangeStatus, 'N') AS wExchangeStatus
			,ISNULL(otd.wCapLimitAmt, 0) AS wCapLimitAmt
			,otd.wForeignType
			,otd.wForeignCommRate
			,ISNULL(otd.wIsSecretPlay, 'N') AS wIsSecretPlay
			,ISNULL(otd.wIsMaxIOU, 'N') AS wIsMaxIOU
			,ISNULL(otd.wStoreLocal, 0) AS wStoreLocal
			,ISNULL(otd.wLocalFxRate, 0) AS wLocalFxRate
			,ISNULL(otd.wMaxIOUHoldAmt, 0) AS wMaxIOUHoldAmt
			,ISNULL(otd.wIsStoreLocal, 'N') AS wIsStoreLocal
			,ISNULL(otdLast.RowID,0) AS wLastBPlayTranDtlRID
			,otd.wAuthBy
			,ISNULL(cteTips.wTips,0) AS wTips
			,ISNULL(cteCash.wTotalAmt, 0) AS wBPlayCashAmt
			,otd.wRollAmount
			,otd.wTelbSessionID
			,ts.wRollTranYearMth
			,otd.wTelebetRid
			,otd.wTelebetSessionID
			,otd.wExchangeCurrCode
			,otd.wIOURtnDigit
			,otd.wRollSource
			,otd.wIsDiffRate
			,ettd.RowID AS wTelebetTranDtlRowID
			,otd.wRateType
			,otd.wSourceCurrCode
			,otd.wRewardCommRate,
			--重要***************** Update Live時要Sync  SUNERP.dbo.TelebetTranPlayTypeInfo  table ***************************
			--2019-02-20 加上check 是否是電投新版，用於Check B數管理--> B數交易Button 能否Click
			wIsTelebetTranV3 = (CASE WHEN EXISTS(SELECT 1 FROM SUNERP.dbo.TelebetTranPlayTypeInfo ttpti WHERE ttpti.RefNo = otd.wRefNo)  THEN 'Y' ELSE 'N' END)
		FROM #sBPlayTran AS otd
		--FROM cteAllBplayTran AS ot
		--INNER JOIN cteAllBplayTranDtl AS otd
		--	ON ot.RowID = otd.wBPlayTranRID
		left JOIN cteAllBPlayTranSettle AS ts
		    ON otd.wBPlayTranRID = ts.wBPlayTranRID
		LEFT OUTER JOIN cteBPlayTranSeqNo AS seq
			ON otd.wBPlayTranRID = seq.wBPlayTranRID
		LEFT OUTER JOIN #sBPlayTran AS otdLast
			ON otd.wBPlayTranRID = otdLast.wBPlayTranRID
				AND otdLast.wSeqNo = seq.wLastSeqNo
				AND otdLast.wStatusBPlay <> '9'
		--LEFT OUTER JOIN dbo.mAgent AS ma
		--	ON otd.wAgentCodeIn = ma.wAgentCodeIn
		LEFT OUTER JOIN dbo.mUsr AS p
			ON p.RowID = otd.wUpdBy
		LEFT OUTER JOIN dbo.mUsr AS pS
			ON pS.RowID = otd.wStartBy
		LEFT OUTER JOIN dbo.mUsr AS pE
			ON pE.RowID = otd.wEndBy
		LEFT OUTER JOIN dbo.mCustomer AS c
			ON c.RowID = otd.wCustomerRID
				AND otd.wAgentCodeIn = c.wAgentCodeIn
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
			ON cteInvolve.wBPlayTranRID = otd.wBPlayTranRID
		LEFT JOIN cteBPlayTipsInOut AS cteTips
			ON otd.RowID = cteTips.wBPlayTranDtlRID
		LEFT JOIN cteBPlayCashInOut AS cteCash
			ON otd.RowID = cteCash.wBPlayTranDtlRID
		LEFT JOIN cteTelebetTranDtl_BPlay ettd
			ON otd.wRefNo = ettd.wBPlayRefNo
	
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

	IF OBJECT_ID('tempdb..#sBPlayTran') IS NOT NULL
		DROP TABLE #sBPlayTran
END






GO

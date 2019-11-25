SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[eBPlayTranInsertUpdate] (
    @pRtnCode 					INT = 0 OUTPUT,
	@pErrMessage				NVARCHAR(MAX) = '' OUTPUT,
    @pSessionInfo				NVARCHAR(255) = '',
	@pMainCompNo				INT,
    @pUserLineGrp				NVARCHAR(10),
	@pXMLBPlayTranDtl			XML,
    @pXMLBPlayTranAgentLst		XML,
	@pXMLBPlayTranDtlInOut		XML
)
AS
BEGIN
	SET NOCOUNT ON;
	SET XACT_ABORT ON;

    SELECT @pRtnCode = -1, @pErrMessage = 'INIT';

    DECLARE 
    	@sDocHandleBPlayTranDtl		INT,
        @sDocHandleBPlayTranAgent		INT,	
		@sDocHandleBPlayTranDtlInOut	INT

    BEGIN TRY
	    EXEC sp_xml_preparedocument @sDocHandleBPlayTranDtl OUTPUT, @pXMLBPlayTranDtl
		EXEC sp_xml_preparedocument @sDocHandleBPlayTranAgent OUTPUT, @pXMLBPlayTranAgentLst
		EXEC sp_xml_preparedocument @sDocHandleBPlayTranDtlInOut OUTPUT, @pXMLBPlayTranDtlInOut
    
		---------------------
		SELECT
			*
		INTO
			#sBPlayTranDtl
		FROM OPENXML (@sDocHandleBPlayTranDtl, 'DataSet/Record', 1)
		WITH (
			RowID BIGINT, wBPlayTranRID BIGINT, wSeqNo INT, wCompNo INT, wCageCodeIn VARCHAR(14), wCurDateTime DATETIME2, wDate DATETIME2, wShift VARCHAR(1), 
			wGunterID NVARCHAR(30), wPeriodCodeIn VARCHAR(14), wGameSite int,wGameSiteTax NUMERIC(18, 4), wAgentCodeIn varchar(14),  wRollTranNo VARCHAR(14),  wCommType VARCHAR(5),
			wCommRate NUMERIC(18, 4), wTableName NVARCHAR(50), wPlayType VARCHAR(10),wRemark NVARCHAR(1000), wStatusPlace VARCHAR(5), wStatusBPlay VARCHAR(5), wStatusSMS VARCHAR(5),
			wCapital NUMERIC(18, 4), wCapitalTemp NUMERIC(18, 4), wCapitalTempSMS NUMERIC(18, 4), wCapitalCurrCode VARCHAR(3), wCapitalFxRate NUMERIC(12,6), wCustAmount NUMERIC(18, 4), 
			wCustCurrCode VARCHAR(3), wCustFxRate NUMERIC(12,6),wSettleCurrCode VARCHAR(3) ,wAmount NUMERIC(18, 4), wRolling NUMERIC(18, 4), wWinLoss NUMERIC(18, 4), wUpdBy BIGINT, wUpdDt DATETIME2,
			wAgentCode_Display NVARCHAR(30), wAgentCName NVARCHAR(30),  wUpdCName NVARCHAR(30), 
            wUpdEName NVARCHAR(40), wCustomerRID BIGINT, wttlRolling NUMERIC(18, 4), wttlWinLose NUMERIC(18, 4), wttlCapital NUMERIC(18, 4), wRefNo NVARCHAR(20), wHRowID BIGINT,
			wCustCName NVARCHAR(30), wGameSiteName NVARCHAR(50), wIntroducerAgentCName NVARCHAR(30),wNewGameSite VARCHAR(50), wStartBy BIGINT, wEndBy BIGINT, wSendAgentSMS VARCHAR(1),
            wSPIOURefNo NVARCHAR(15), wOpenBalance NUMERIC(18, 4), wOpenBalanceRemark NVARCHAR(500),            
    	    wGunterLogin NVARCHAR(30), wGunterPassword NVARCHAR(30), wExternalAgentCodeName NVARCHAR(100),
	        wFollowStaff NVARCHAR(100), wCapitalFxRateDiv NUMERIC(12,6), wCustFxRateDiv NUMERIC(12,6), wCapitalTempRemark NVARCHAR(100),
            wCustToCompFxRate NUMERIC(12,6), wCustToCompFxRateDiv NUMERIC(12,6),
            wCapitalToCompFxRate NUMERIC(12,6), wCapitalToCompFxRateDiv NUMERIC(12,6),
			wCompCommRate NUMERIC(18, 4), wCompDrinkRate NUMERIC(18, 4), wCompDiscountRebateRate NUMERIC(18, 4),
			wOnTableCapitalAmt NUMERIC(18, 4),
            wIsAdminMode VARCHAR(10),
			wBPlayType VARCHAR(2),
			wCurrCode VARCHAR(3),wCountryCode NVARCHAR(50),
			wAddCustType VARCHAR(1),
			wCapitalType NVARCHAR(15),
			wDrinkRate NUMERIC(18, 4),wDiscountRebateRate NUMERIC(18, 4), wCreditDay NUMERIC(18, 4),wExpense NUMERIC(18, 4),wCashOut NUMERIC(18, 4), wAirTicketRebate NUMERIC(18, 4),
			wCustExtID NVARCHAR(20),wCustExtName NVARCHAR(50),wCustType char(1),wTableCheckOutAmt NUMERIC(18, 4), wCapLimit char(1), wGuarantor NVARCHAR(50) ,wExchangeStatus CHAR(1), wCapLimitAmt NUMERIC(18, 4), 
			wForeignType Char(1), wForeignCommRate NUMERIC(18, 4), wIsSecretPlay CHAR(1), wIsMaxIOU CHAR(1),wStoreLocal NUMERIC(18,4),wLocalFxRate NUMERIC(12,6),wMaxIOUHoldAmt NUMERIC(18,4),wIsStoreLocal CHAR(1),
			wChipCode VARCHAR(10),wTelbSessionID VARCHAR(50),wAgentPaySettle CHAR(1),wAuthBy BIGINT
		)
        
		SELECT
			*
		INTO
			#sBPlayTranAgent
		FROM OPENXML (@sDocHandleBPlayTranAgent, 'DataSet/Record', 1)
		WITH (
			RowID BIGINT, wBPlayTranRID BIGINT, wAgentCodeIn varchar(14), wParticipantName NVARCHAR(40), wParticipantType NVARCHAR(15), 
			wRatio NUMERIC(18, 4), wCommRate NUMERIC(18, 4), wUpdBy BIGINT, wUpdDt DATETIME2, wCName NVARCHAR(50), wShareRatio NUMERIC(18, 4)
		)	   

		SELECT
			*
		INTO
			#sBPlayTranDtlInOut
		FROM OPENXML (@sDocHandleBPlayTranDtlInOut, 'DataSet/Record', 1)
		WITH (
			RowID BIGINT, wBPlayTranDtlRID BIGINT, wCurDateDateTime DATETIME2,wInOutType NVARCHAR(5),wAmount NUMERIC(18,4),
			wCustFxRate NUMERIC(12,6),wCustFxRateDiv NUMERIC(18,4),wCustToCompFxRate NUMERIC(18,4), wCustToBPlaySiteFxRate NUMERIC(18,4),
			wCustomerRID BIGINT,wCustCName NVARCHAR(50),wCustExtID NVARCHAR(25),wCustExtName NVARCHAR(50),wRefNo VARCHAR(20),
			wCustToCompFxRateDiv NUMERIC(12,6), wCustToBPlaySiteFxRateDiv NUMERIC(18,4),
			wRemark NVARCHAR(500), wUpdBy BIGINT, wUpdDt DATETIME2, wCName NVARCHAR(50), wExpType NVARCHAR(5), wRecordState INT

		)	
		---------------------
		-- Update wIsSecretPlay, prevent client side missmatch problem
		UPDATE bt SET wIsSecretPlay = (CASE WHEN (SELECT isnull(SUM(bta.wRatio+bta.wShareRatio),0) FROM #sBPlayTranAgent bta WHERE bta.wAgentCodeIn = bt.wAgentCodeIn) >0
										THEN 'N' ELSE 'Y' END)
			From #sBPlayTranDtl bt
		---------------------

   	DECLARE		
    	@sIsNewBPlayTran					BIT = 0,
    	@sBPlayTranRID					BIGINT,
       	@sBPlayTranDtlRID					BIGINT,
        @sBPlayTranDtlSeqNo				INT,
        @sBPlayTranRollTranNo				VARCHAR(14),
        @sBPlayTranUpdDt					DATETIME2,
        @sBPlayTranUpdBy					BIGINT,
        @sBPlayCompCommRate				NUMERIC(18, 4),
		@sBPlayCompDrinkRate				NUMERIC(18, 4),		
		@sBPlayCompDiscountRebateRate		NUMERIC(18, 4),	
        @sBPlaySite						VARCHAR(50),
        @sBPlaySiteTax					NUMERIC(18, 4),
        @sBPlayTranRefNo					VARCHAR(15) = '',
        @sBPlayTranSPIOURefNo				VARCHAR(15) = '',
        @sDtlStatusBPlay					VARCHAR(5) = '',
        @sDtlStatusPlace					VARCHAR(5) = '',
        @sDtlIsAdminMode					VARCHAR(10) = 'N',
        @sIsMainCompInvolve					INT = 0,
        
        @sGameSiteExists					INT = 0,
        @sGameSiteActive					VARCHAR(1) = 'Y',
        @sGameSiteCode						INT,
        @sGameSiteSeqNo						INT,
        @sGameSiteTaxExists					INT = 0,

		@sCurrentDateTime					DATETIME2,
		@sCurrentAccountDate				DATETIME, -- used by eBPlayTran and eBPlayTranDtl wDate column
		@sCurrentAccountShift				VARCHAR(1),
		@sTranCompNo						INT,
		@sBPlayType						VARCHAR(2),
		@sBPlayTourNo						NVARCHAR(20),
		@sCapital							NUMERIC(18, 4),
		@sBPlayTourGuide					BIGINT,
		@sAddCustType						VARCHAR(1),
		@sBPlayDtlRemark					NVARCHAR(1000),
		@sCapitalType						VARCHAR(15),
		@sCustomerRID						BIGINT,
		@sCustCName							NVARCHAR(20),
		@sCustExtID							NVARCHAR(20),
		@sCustExtName						NVARCHAR(50),
		@sTourType							VARCHAR(10)

Create Table #tmpDeletedBPlayTranDtlInOut(
	RowID BIGINT,
    wBPlayTranDtlRID BIGINT, 
	wRecordState INT

)


	SELECT @sCustCName = wCustCName,@sAddCustType = wAddCustType,@sCapital = wCapital,@sBPlayDtlRemark = wRemark, @sBPlayTranUpdBy = wUpdBy, 
           @sBPlayTranUpdDt = wUpdDt,@sCapitalType = wCapitalType FROM #sBPlayTranDtl
		    
	SELECT @sBPlayTranRID = wBPlayTranRID,@sCustExtID = wCustExtID,@sCustExtName = wCustExtName FROM #sBPlayTranDtl

	--To Get the tour leader Guide (wAgentcodeIn)
	SELECT @sCustomerRID = wCustomerRID ,@sBPlayTranRefNo = wRefNo FROM #sBPlayTranDtl
	SELECT @sBPlayTranDtlSeqNo = wSeqNo,@sDtlStatusBPlay = wStatusBPlay,@sDtlStatusPlace = wStatusPlace FROM #sBPlayTranDtl    
	
    SELECT @sBPlayTranRollTranNo = MAX(wRollTranNo), @sTranCompNo = MAX(wCompNo), @sBPlayCompCommRate = MAX(wCompCommRate),
			@sBPlayCompDrinkRate = MAX(wCompDrinkRate), @sBPlayCompDiscountRebateRate= MAX(wCompDiscountRebateRate) FROM #sBPlayTranDtl;   

	-------------------------------------------------------------------------------------------------------------------------------------	
    SET @sCurrentDateTime = DATEADD(HOUR,8,GETUTCDATE());
	SELECT @sCurrentAccountDate=wDate, @sCurrentAccountShift=wShift from eCompShift Where wCompNo = @sTranCompNo And wComplete = 0
	-------------------------------------------------------------------------------------------------------------------------------------

	INSERT INTO #tmpDeletedBPlayTranDtlInOut(RowID,wBPlayTranDtlRID,wRecordState)
	SELECT RowID,wBPlayTranDtlRID,wRecordState FROM #sBPlayTranDtlInOut WHERE wRecordState = 2

	/*
	wStatusPlace
	1 = Not Confirm
	2 = Confirm
	3 = Not Approved

	wStatusBPlay
	1 設定中 
	2 要求開場 
	3 要求修改 
	4 要求取消 
	5 要求加彩 
	6 要求離場 
	9 已取消 
	10 已離場
	11 己結算
	*/
	-------------------------------------------------------------------------
            -- If wStatusBPlay = 2, save wUpdBy to wStartBy, if =5, save to wEndBy
            UPDATE
            	#sBPlayTranDtl
            SET
            	wStartBy = CASE WHEN wStatusBPlay = '2' THEN wUpdBy ELSE wStartBy END,
                wEndBy = CASE WHEN wStatusBPlay = '6' THEN wUpdBy ELSE wEndBy END
            -- END wStartBy, wEndBy

        	-- IF THERE IS wStatusBPlay Changes ---
            UPDATE
            	tmp
            SET
            	-- 已結算就唔轉PlaceStatus
            	tmp.wStatusPlace = CASE WHEN tmp.wStatusBPlay = '11' THEN 2 ELSE 1 END 
	        FROM 
            	eBPlayTranDtl otd
            INNER JOIN
    	    	#sBPlayTranDtl tmp ON otd.RowID = tmp.RowID
            WHERE
            	otd.wStatusBPlay != tmp.wStatusBPlay
            OR
            	(otd.wStatusBPlay = '5' AND tmp.wCapital != ISNULL(tmp.wCapitalTemp + tmp.wCapital, tmp.wCapital))
           -- END If THERE IS wStatusBPlay Changes 

	-------------------------------------------------------------------------


	-- IF 加彩 Free Hold Amt
	-- 之後系統POP UP 再加
	IF (@sDtlStatusBPlay = '5')
	BEGIN
		
		DECLARE @sPeriodCodeIn VARCHAR(14), @sShiftDate DATETIME2, @sShift VARCHAR(2)

		SELECT 
		@sPeriodCodeIn = isnull(sp.wPeriodCodeIn, '')
		, @sShiftDate=cs.wDate
		, @sShift = cs.wShift 
			From mSettlePeriod sp
			inner Join eCompShift cs on cs.wCompNo=sp.wCompNo
			Where cs.wCompno = (SELECT TOP 1 wCompNo FROM eCapitalTran WHERE wBPlayRefNo = @sBPlayTranRefNo AND wTranType = 'CS' AND wType = 'H' AND wStatus = 'O') and cs.wComplete=0 And cs.wDate between sp.wStartDate And sp.wEndDate  

		INSERT INTO eCapitalTran
		(wCompNo,wCageCodeIn,wDate,wCurDateTime,wShift,wOrgDate,wTranType,wAgentCodeIn,wDepositor,wRefNo,wChipCode,wAmount,wAmount_ToNew,wDayIssueInterest,wType,wRemark,wStatus,wLastSettleDate,wTotSetAmt,wPeriodCodeIn,wPrtPage,wPrtRow,wLinkRefNo,wGuid,wUpdBy,wUpdDt,wIsInternal,wIsInterest,wInterestYearMth,wAuthBy,wCustomerRid,wRate,wIsIncludeCredit,wVoidRid,wIsVoid,wIOURid,wIOUType,wIOURefNo,wFreezeType,wOperateRefNo,wForeignRefNo,wForeignTourNo,wCurrCode,wFxRate,wAmountHKD,wAmount_ToNewHKD,wTotSetAmtHKD,wMType,wBPlayRefNo)
		SELECT
		wCompNo,wCageCodeIn
		,@sShiftDate as wDate
		,DATEADD(HOUR,8,GETUTCDATE()) as wCurDateTime
		,@sShift as wShift
		,DATEADD(HOUR,8,GETUTCDATE()) as wOrgDate
		,'CR'
		,wAgentCodeIn,wDepositor,wRefNo,wChipCode,wAmount,wAmount_ToNew,wDayIssueInterest,wType
		,N'[系統修改' + CONVERT(VARCHAR(50), GETDATE(), 20) + ' ' + @sBPlayTranRefNo + N' - 加彩' as wRemark
		,wStatus
		,wLastSettleDate
		,wTotSetAmt
		,@sPeriodCodeIn as wPeriodCodeIn
		,wPrtPage,wPrtRow,wLinkRefNo,wGuid,wUpdBy,wUpdDt,wIsInternal,wIsInterest,wInterestYearMth,wAuthBy,wCustomerRid,wRate,wIsIncludeCredit,wVoidRid,wIsVoid,wIOURid,wIOUType,wIOURefNo,wFreezeType,wOperateRefNo,wForeignRefNo,wForeignTourNo,wCurrCode,wFxRate,wAmountHKD,wAmount_ToNewHKD,wTotSetAmtHKD,wMType,wBPlayRefNo
		FROM eCapitalTran WHERE wBPlayRefNo = @sBPlayTranRefNo AND wTranType = 'CS' AND wType = 'H' AND wStatus = 'O'
		
		UPDATE eCapitalTran SET 
		wTotSetAmt = wAmount
		,wTotSetAmtHKD = wAmountHKD
		,wStatus = 'C' 
		,wLastSettleDate = DATEADD(HOUR,8,GETUTCDATE())
		WHERE wBPlayRefNo = @sBPlayTranRefNo AND wStatus = 'O'
	END

	-- 直接跳過場面確認
		UPDATE
           	tmp
        SET
            wStatusPlace = '2',
            wStatusBPlay = CASE wStatusBPlay 
                				WHEN '3' THEN '1'		-- 外場, 修改 => 設定中
                                WHEN '4' THEN '9'		-- 外場, 取消 => 已取消
                                WHEN '6' THEN '10'		-- 外場, 離場 => 已離場
                				ELSE wStatusBPlay END,
            wCapital = CASE WHEN wStatusBPlay = '5' THEN wCapital + wCapitalTemp ELSE wCapital END,
            wCapitalTempSMS = CASE WHEN wStatusBPlay = '5' THEN wCapitalTemp ELSE 0 END,
            wRemark = CASE WHEN wStatusBPlay = '5' And wCapitalTemp <>0 THEN 
			ISNULL(wRemark + CHAR(13), '') + N'加彩' + CAST(dbo.FormatNumber(wCapitalTemp / 10000, 2, 2) AS NVARCHAR(30)) + N'萬, ' + isnull(wCapitalTempRemark,'') 
			ELSE wRemark END
		FROM 
			#sBPlayTranDtl tmp 
			WHERE
			tmp.wBPlayTranRID = (select top 1 wBPlayTranRID from #sBPlayTranDtl)
			 
			   
		-- 加完彩清番個數佢
		UPDATE
            tmp
        SET 
            wCapitalTemp = 0
		FROM 
			#sBPlayTranDtl tmp 

------------------------------------------------------------------------------------------------------

   	SELECT 
       	@sBPlaySite = CASE WHEN ISNULL(wNewGameSite, '') = '' THEN wGameSiteName ELSE wNewGameSite END, 
        @sBPlayTranDtlSeqNo = wSeqNo,
        @sBPlaySiteTax = wGameSiteTax, 
        @sBPlayTranUpdBy = wUpdBy, 
        @sBPlayTranUpdDt = wUpdDt,
        @sBPlayTranRID = wBPlayTranRID,
        @sDtlStatusBPlay = wStatusBPlay,
        @sDtlStatusPlace = wStatusPlace,
        @sDtlIsAdminMode = wIsAdminMode,
		@sBPlayType = 'BT'
    FROM 
      	#sBPlayTranDtl    

--SELECT * from #sBPlayTranDtl;

--select * from #tempBPlayTourDtl; return; 


    BEGIN TRAN tranBPlayTranDtl
    	


		-- New Record ------------------------------------------------------------------------------------------------------------------------------------
		-- eBPlayTran, suppose only 1 row data for each call -------------------------------------------------
        IF (SELECT COUNT(*) FROM #sBPlayTranDtl WHERE wBPlayTranRID = 0) > 0 BEGIN
           	--DECLARE @sRtnBPlayTranRefNo BIGINT
            DECLARE @sUpdBy BIGINT;
            SELECT @sUpdBy = wUpdBy FROM #sBPlayTranDtl;
			declare @sTmpRtnBPlayTranRefNo VARCHAR(15) = ''
			exec dbo.spaGetAutoGenRefNo -1, @sTranCompNo, 'B_TRAN', @sTmpRtnBPlayTranRefNo output;
			SET @sBPlayTranRefNo = @sTmpRtnBPlayTranRefNo
			INSERT INTO eBPlayTran (
            	wCompNo, wCageCodeIn, wCurDateTime, wDate, wShift, wPeriodCodeIn, 
                wAgentCodeIn, wStatus, wStatusSMS, 
	            wCapital, wRolling, wWinLoss,
                wUpdBy, wUpdDt,  wRefNo, wStartDate, wEndDate, wLastSeqNo,
				wBPlayType,
				wCurrCode,
				wCustomerRID,wCustCName,wCustExtID,wCustExtName,wCompCommRate,wCompDrinkRate,
				wCompDiscountRebateRate,wCapLimit,wGuarantor,wExchangeStatus,wCapLimitAmt,wForeignType,wForeignCommRate,wIsSecretPlay,wIsMaxIOU,wStoreLocal,wLocalFxRate,wMaxIOUHoldAmt,wIsStoreLocal,wTelbSessionID
                )
            SELECT
            	wCompNo, wCageCodeIn, @sCurrentDateTime, @sCurrentAccountDate, @sCurrentAccountShift, f.wPeriodCodeIn,
                f.wAgentCodeIn, CASE WHEN wStatusBPlay = '1' THEN '1' ELSE '2' END, 'O', 
                wCapital, wRolling, wWinLoss, 
                f.wUpdBy, @sCurrentDateTime, @sBPlayTranRefNo,
				f.wDate as wStartDate, null as wEndDate, 1 as wLastSeqNo,
				f.wBPlayType,
				f.wCurrCode,
				f.wCustomerRID, f.wCustCName,f.wCustExtID,f.wCustExtName,f.wCompCommRate,f.wCompDrinkRate,f.wCompDiscountRebateRate,f.wCapLimit,f.wGuarantor,f.wExchangeStatus,f.wCapLimitAmt,f.wForeignType,f.wForeignCommRate,f.wIsSecretPlay,f.wIsMaxIOU,f.wStoreLocal,f.wLocalFxRate,f.wMaxIOUHoldAmt,f.wIsStoreLocal,f.wTelbSessionID
        	FROM
            	#sBPlayTranDtl f	      
		
			SET @sBPlayTranRID = (SELECT TOP 1 RowID FROM eBPlayTran WHERE wRefNo = @sBPlayTranRefNo)
			SET @sBPlayTranRID = SCOPE_IDENTITY();
            SET @sIsNewBPlayTran = 1;
        END
		

        SELECT TOP 1 @sBPlayTranDtlRID = RowID FROM #sBPlayTranDtl
		IF ISNULL(@sBPlayTranDtlRID, 0) = 0 
		BEGIN -- 新增BPlayTranDtl
        	SELECT @sBPlayTranDtlSeqNo = MAX(wSeqNo) FROM eBPlayTranDtl WHERE RowID = @sBPlayTranDtlRID
			SET @sBPlayTranDtlSeqNo = ISNULL(@sBPlayTranDtlSeqNo, 0)

               
			 INSERT INTO 
    	    	eBPlayTranDtl (wBPlayTranRID, wSeqNo, wCompNo, wCageCodeIn, wCurDateTime, wDate, wShift, wGunterID, wPeriodCodeIn, 
                wGameSite, wGameSiteTax, wAgentCodeIn,  wRollTranNo, wCommType, wCommRate, wTableName, 
                wPlayType, wRemark, wStatusPlace, wStatusBPlay, wStatusSMS, wCapital, wCapitalCurrCode, wCapitalFxRate, wCustAmount, 
                wCustCurrCode, wCustFxRate,wSettleCurrCode, wAmount, wRolling, wWinLoss, wStartBy, wEndBy, wUpdBy, wUpdDt, wSendAgentSMS, wOpenBalance, 
                wOpenBalanceRemark, wGunterLogin, wGunterPassword, wExternalAgentCodeName, wFollowStaff, wCapitalFxRateDiv, wCustFxRateDiv, 
                wCapitalTempRemark, wCustToCompFxRate, wCustToCompFxRateDiv, wCapitalToCompFxRate, wCapitalToCompFxRateDiv, wOnTableCapitalAmt,wCapitalType,
				wDrinkRate, wDiscountRebateRate, wCreditDay, wExpense, wCashOut, wAirTicketRebate, wCustType, wAgentPaySettle, wChipCode, wTableCheckOutAmt, wAuthBy)
        
			SELECT 
        		@sBPlayTranRID, f.wSeqNo, f.wCompNo, wCageCodeIn, @sCurrentDateTime, @sCurrentAccountDate, @sCurrentAccountShift, wGunterID, wPeriodCodeIn, 
                wGameSite, wGameSiteTax, wAgentCodeIn,  wRollTranNo,  wCommType, wCommRate, wTableName, 
                wPlayType, ISNULL(wRemark, ''), wStatusPlace, wStatusBPlay, '0', f.wCapital, wCapitalCurrCode, wCapitalFxRate, 
                wCustAmount, wCustCurrCode, wCustFxRate,wSettleCurrCode, 				
				(CASE WHEN wAmount = 0 THEN
					f.wCapital  
					* dbo.fnZeroThanOneElseValue(wCapitalFxRate) 
					* dbo.fnZeroThanOneElseValue(wCustFxRate) 
					/ dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv)
					/ dbo.fnZeroThanOneElseValue(wCustFxRateDiv) ELSE wAmount END) as wAmount,
				wRolling, wWinLoss, wStartBy, wEndBy, wUpdBy, wUpdDt, wSendAgentSMS, 
                wOpenBalance, wOpenBalanceRemark, wGunterLogin, wGunterPassword, wExternalAgentCodeName, wFollowStaff, wCapitalFxRateDiv, 
                wCustFxRateDiv, wCapitalTempRemark,
				--wCustToCompFxRate, wCustToCompFxRateDiv, wCapitalToCompFxRate, wCapitalToCompFxRateDiv,
				wCustFxRate, wCustFxRateDiv, wCapitalFxRate, wCapitalFxRateDiv,
			    wOnTableCapitalAmt,f.wCapitalType,
				f.wDrinkRate, f.wDiscountRebateRate, f.wCreditDay, f.wExpense, f.wCashOut, f.wAirTicketRebate,f.wCustType, f.wAgentPaySettle, f.wChipCode,f.wTableCheckOutAmt, f.wAuthBy
	        FROM 
    	    	#sBPlayTranDtl f

			SET @sBPlayTranDtlRID = (SELECT TOP 1 rowId FROM eBPlayTranDtl ORDER BY wCurDateTime DESC)
			
		END

		-- Edit Record ------------------------------------------------------------------------------------------------------------------------------------
        ELSE BEGIN 
        	SELECT @sBPlayTranRID = wBPlayTranRID FROM #sBPlayTranDtl;
            
        	UPDATE 
            	ot
            SET
            	wCustomerRID = otd.wCustomerRID,
                wAgentCodeIn = otd.wAgentCodeIn,
                --wCapitalHKD = otd.wCapital, 
                --wRollingHKD = otd.wRolling, 
                --wWinLossHKD = otd.wWinLoss
				wCapital = otd.wCapital, 
                wRolling = otd.wRolling, 
                wWinLoss = otd.wWinLoss,
				wCustExtID = otd.wCustExtId,
				wCustExtName = otd.wCustExtName,
				wCompCommRate = otd.wCompCommRate,
				wCompDrinkRate = otd.wCompDrinkRate,
				wCompDiscountRebateRate = otd.wCompDiscountRebateRate,
				wCapLimit = otd.wCapLimit,
				wGuarantor = otd.wGuarantor,
				wExchangeStatus = otd.wExchangeStatus,
				wCapLimitAmt = otd.wCapLimitAmt,
				wForeignType = otd.wForeignType,
				wForeignCommRate = otd.wForeignCommRate,
				wIsSecretPlay = otd.wIsSecretPlay,
				wIsMaxIOU = otd.wIsMaxIOU,
				wStoreLocal = otd.wStoreLocal,
				wLocalFxRate = otd.wLocalFxRate,
				wMaxIOUHoldAmt = otd.wMaxIOUHoldAmt,
				wIsStoreLocal = otd.wIsStoreLocal,
				wTelbSessionID =otd.wTelbSessionID

            FROM
            	eBPlayTran ot
            INNER JOIN
            	#sBPlayTranDtl otd ON ot.rowID = otd.wBPlayTranRID
            WHERE
        		ot.wCustomerRID != otd.wCustomerRID OR
                ot.wAgentCodeIn != otd.wAgentCodeIn OR
              	ot.wCapital != otd.wCapital OR
                ot.wRolling != otd.wRolling OR
                ot.wWinLoss != otd.wWinLoss OR
				ot.wCustExtID != otd.wCustExtID OR
				ot.wCompCommRate != otd.wCompCommRate OR
				ot.wCompDrinkRate != otd.wCompDrinkRate OR
				ot.wCompDiscountRebateRate != otd.wCompDiscountRebateRate OR
				isnull(ot.wCapLimit,'N') != otd.wCapLimit OR
				isnull(ot.wGuarantor,'') != otd.wGuarantor OR
				isnull(ot.wExchangeStatus,'') != otd.wExchangeStatus OR
				isnull(ot.wCapLimitAmt,0) != otd.wCapLimitAmt OR
				isnull(ot.wForeignType,'N') != otd.wForeignType OR
				isnull(ot.wForeignCommRate, 0) != otd.wForeignCommRate OR
				isnull(ot.wIsSecretPlay,'N') != otd.wIsSecretPlay OR
				isnull(ot.wIsMaxIOU,'N') != otd.wIsMaxIOU OR
				isnull(ot.wStoreLocal,0) != otd.wStoreLocal OR
				isnull(ot.wLocalFxRate,0) != otd.wLocalFxRate OR
				isnull(ot.wMaxIOUHoldAmt,0) != otd.wMaxIOUHoldAmt OR
				isnull(ot.wIsStoreLocal,'N') != otd.wIsStoreLocal

			-- 修改BPlayTranDtl
	        UPDATE
            	otd
            SET
        		wBPlayTranRID = tmp.wBPlayTranRID, 
                wSeqNo = tmp.wSeqNo, 
                wCompNo = tmp.wCompNo, 
                wCageCodeIn = tmp.wCageCodeIn, 
                wCurDateTime = tmp.wCurDateTime, 
                wDate = tmp.wDate, 
                wShift = tmp.wShift, 
                wGunterID = tmp.wGunterID,
                wPeriodCodeIn = tmp.wPeriodCodeIn, 
                wGameSite = tmp.wGameSite, 
                wGameSiteTax = tmp.wGameSiteTax, 
                wAgentCodeIn = tmp.wAgentCodeIn, 
                --wIntroducer = tmp.wIntroducer, 
                wRollTranNo = tmp.wRollTranNo, 
                --wMutiplyPercentage = tmp.wMutiplyPercentage, 
                wCommType = tmp.wCommType, 
               
                wTableName = tmp.wTableName, 
                wPlayType = tmp.wPlayType, 
                wRemark = ISNULL(tmp.wRemark,''), 
                wStatusPlace = tmp.wStatusPlace, 
                wStatusBPlay = tmp.wStatusBPlay, 
                wStatusSMS = tmp.wStatusSMS, 
                wCapital = tmp.wCapital, 
                wCapitalTemp = tmp.wCapitalTemp,
                wCapitalTempSMS = tmp.wCapitalTempSMS,
                wCapitalCurrCode = tmp.wCapitalCurrCode, 
              
                wCustAmount = tmp.wCustAmount, 
                wCustCurrCode = tmp.wCustCurrCode, 
               
				wSettleCurrCode=tmp.wSettleCurrCode,
                wAmount = tmp.wAmount, 
			    wRolling = tmp.wRolling, 
                wWinLoss = tmp.wWinLoss, 
                wUpdBy = tmp.wUpdBy, 
                wUpdDt = tmp.wUpdDt,
                wStartBy = tmp.wStartBy,
                wEndBy = tmp.wEndBy,
                wSendAgentSMS = tmp.wSendAgentSMS,
                wOpenBalance = tmp.wOpenBalance,
                wOpenBalanceRemark = tmp.wOpenBalanceRemark,
				wGunterLogin = tmp.wGunterLogin, 
                wGunterPassword = tmp.wGunterPassword, 
                wExternalAgentCodeName = tmp.wExternalAgentCodeName, 
                wFollowStaff = tmp.wFollowStaff, 
           
                wCapitalTempRemark = tmp.wCapitalTempRemark,
               
                wOnTableCapitalAmt = tmp.wOnTableCapitalAmt,
				wCapitalType = tmp.wCapitalType,
				wExpense = tmp.wExpense,
				wCashOut = tmp.wCashOut,
				wCommRate = tmp.wCommRate,
				wDrinkRate = tmp.wDrinkRate, 
				wAirTicketRebate = tmp.wAirTicketRebate,
				wDiscountRebateRate = tmp.wDiscountRebateRate,
				wCreditDay = tmp.wCreditDay,

				wCapitalFxRate = tmp.wCapitalFxRate, 
				wCapitalFxRateDiv = tmp.wCapitalFxRateDiv,
				wCustFxRate = tmp.wCustFxRate,  
                wCustFxRateDiv = tmp.wCustFxRateDiv,

				wCustToCompFxRate = tmp.wCustFxRate, 
                wCustToCompFxRateDiv = tmp.wCustFxRateDiv,
                wCapitalToCompFxRate = tmp.wCapitalFxRate,
                wCapitalToCompFxRateDiv = tmp.wCapitalFxRateDiv,

				--wAgentPaySettle = tmp.wAgentPaySettle,   // update at below with @sBPlayTranRID 
				wCustType = tmp.wCustType,
				wChipCode = tmp.wChipCode,
				wTableCheckOutAmt = tmp.wTableCheckOutAmt,
				wAuthBy = tmp.wAuthBy
				/*
				客與公司Rate should be the same
				--wCustToCompFxRate = tmp.wCustToCompFxRate, 
    --            wCustToCompFxRateDiv = tmp.wCustToCompFxRateDiv,
    --            wCapitalToCompFxRate = tmp.wCapitalToCompFxRate,
    --            wCapitalToCompFxRateDiv = tmp.wCapitalToCompFxRateDiv,
				*/
				
				
	        FROM 
            	eBPlayTranDtl otd
            INNER JOIN
    	    	#sBPlayTranDtl tmp ON otd.RowID = tmp.RowID


			UPDATE
            	otd
            SET
				wAgentPaySettle = tmp.wAgentPaySettle
	        FROM 
            	eBPlayTranDtl otd
            INNER JOIN
    	    	#sBPlayTranDtl tmp ON otd.wBPlayTranRID = tmp.wBPlayTranRID
			WHERE
				otd.wBPlayTranRID = @sBPlayTranRID


        END
				
        -- END eBPlayTran, suppose only 1 row data for each call ---------------------------------------------

 SELECT @pRtnCode = -1, @pErrMessage = 'C';


		-- ADMIN Mode -----------------------------------------------------------------------------------------------
		UPDATE
			otd
        SET
			wCapitalCurrCode = tmp.wCapitalCurrCode,
			wCapitalFxRate = tmp.wCapitalFxRate,
            wCapitalFxRateDiv = tmp.wCapitalFxRateDiv,
            wCapitalToCompFxRate = tmp.wCapitalToCompFxRate, 
            wCapitalToCompFxRateDiv = tmp.wCapitalToCompFxRateDiv,
        	wCustCurrCode = tmp.wCustCurrCode,
            wCustFxRate = tmp.wCustFxRate,
            wCustFxRateDiv = tmp.wCustFxRateDiv,
            wCustToCompFxRate = tmp.wCustToCompFxRate, 
            wCustToCompFxRateDiv = tmp.wCustToCompFxRateDiv,
			wAmount = dbo.fnZeroThanOneElseValue(otd.wCapital) * dbo.fnZeroThanOneElseValue(tmp.wCapitalFxRate) / dbo.fnZeroThanOneElseValue(tmp.wCapitalFxRateDiv),
			wCommType = tmp.wCommType,
			wCommRate = tmp.wCommRate,
			wDrinkRate = tmp.wDrinkRate,
			wCreditDay = tmp.wCreditDay,
			wDiscountRebateRate = tmp.wDiscountRebateRate,
			wAirTicketRebate = tmp.wAirTicketRebate			
            --wMutiplyPercentage = tmp.wMutiplyPercentage,
            --wIntroducer = tmp.wIntroducer
        FROM
          	eBPlayTranDtl otd
        INNER JOIN
           	#sBPlayTranDtl tmp ON otd.wBPlayTranRID = tmp.wBPlayTranRID
        WHERE
           	tmp.wIsAdminMode = 'Y'
        AND
        	otd.RowID != tmp.RowID
            
		UPDATE
			otd
        SET
        	wStatusBPlay = CASE tmp.wStatusBPlay 
            					WHEN '3' THEN '1'		-- 外場, 修改 => 設定中
								WHEN '4' THEN '9'		-- 外場, 取消 => 已取消
								WHEN '6' THEN '10'		-- 外場, 離場 => 已離場
								ELSE tmp.wStatusBPlay END,
            wStatusPlace = '2'
        FROM
          	eBPlayTranDtl otd
        INNER JOIN
           	#sBPlayTranDtl tmp ON otd.wBPlayTranRID = tmp.wBPlayTranRID
        WHERE
           	tmp.wIsAdminMode = 'Y'

        -- END ADMIN Mode -------------------------------------------------------------------------------------------

		-- UPDATE HEADER --------------------------------------------------------------------------------------------
		SELECT 
			TOP 1
			@sBPlayTranSPIOURefNo = iou.wSPIOURefNo 
		FROM 
			#sBPlayTranDtl tmp
		INNER JOIN
			eRollTranDtl rtd WITH (NOLOCK) ON rtd.wTranNo = tmp.wRollTranNo
		LEFT JOIN 
			dbo.eRollTranDtlIOU ertdi ON ertdi.wReferRID=rtd.RowID
		INNER JOIN
			eIOUTran iou WITH (NOLOCK) ON ertdi.wIOURefNo = iou.wRefNo
		WHERE 
			rtd.wSetType = 'KEY'
		AND 
			RIGHT(iou.wTranType,1) = 'O' AND ISNULL(iou.wSPIOURefNo, '') != ''

		IF ISNULL(@sBPlayTranSPIOURefNo, '') = '' BEGIN
			SELECT @sBPlayTranSPIOURefNo = wSPIOURefNo FROM #sBPlayTranDtl;
		END
		
		;WITH cteBPlayTranSeqNo AS (
			SELECT
    			wBPlayTranRID,
		        wLastSeqNo = COUNT(wSeqNo)
		    FROM
    			eBPlayTranDtl
	    	WHERE
    			wStatusBPlay != '9' AND wBPlayTranRID = @sBPlayTranRID
		    GROUP BY
    			wBPlayTranRID
		),
		cteUpdateHeader AS (
			SELECT
				otd.wBPlayTranRID, ls.wLastSeqNo,
				-- 最後一場的本金
				/* remark by me
				wCapitalHKD = CAST(SUM(CASE WHEN wSeqNo = ls.wLastSeqNo THEN wCapital ELSE 0 END * dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv)) AS NUMERIC(18, 0)),
				wRollingHKD = CAST(SUM(wRolling * dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv)) AS NUMERIC(18, 0)),
				wWinLossHKD = CAST(SUM(wWinLoss * dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv)) AS NUMERIC(18, 0)),
				*/
				wCapital = CAST(SUM(CASE WHEN wSeqNo = ls.wLastSeqNo THEN wCapital ELSE 0 END * dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv)) AS NUMERIC(18, 0)),
				wRolling = CAST(SUM(wRolling * dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv)) AS NUMERIC(18, 0)),
				wWinLoss = CAST(SUM(wWinLoss * dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv)) AS NUMERIC(18, 0)),
				-- 第一場的來貨人
				--wIntroducer = MAX(CASE WHEN wSeqNo = 1 THEN wIntroducer ELSE '0' END),
				--wMutiplyPercentage = MAX(CASE WHEN wSeqNo = 1 THEN wMutiplyPercentage ELSE '0' END),
                wLastStatusBPlay = MAX(CASE WHEN wSeqNo = ls.wLastSeqNo THEN wStatusBPlay ELSE '' END),
                wLastStatusPlace = MAX(CASE WHEN wSeqNo = ls.wLastSeqNo THEN wStatusPlace ELSE '' END)
			FROM
				eBPlayTranDtl otd
            LEFT JOIN
            	cteBPlayTranSeqNo ls ON otd.wBPlayTranRID = ls.wBPlayTranRID
			WHERE
				otd.wBPlayTranRID = @sBPlayTranRID
			AND
				otd.wStatusBPlay NOT IN ('9')
			GROUP BY
				otd.wBPlayTranRID, ls.wLastSeqNo
		)

   
		UPDATE
			ot
		SET
		/*
			wCapitalHKD = ISNULL(otd.wCapitalHKD, 0),
			wRollingHKD = ISNULL(otd.wRollingHKD, 0),
			wWinLossHKD = ISNULL(otd.wWinLossHKD, 0),*/
		    wCapital = ISNULL(otd.wCapital, 0),
			wRolling = ISNULL(otd.wRolling, 0),
			wWinLoss = ISNULL(otd.wWinLoss, 0),
			--wIntroducer = otd.wIntroducer,
			--wRefNo = ISNULL(@sBPlayTranRefNo, ''),
			wSPIOURefNo = ISNULL(@sBPlayTranSPIOURefNo, ''),
			--wMutiplyPercentage = ISNULL(otd.wMutiplyPercentage, 0),
			wStatus = CASE 
						WHEN wLastStatusBPlay = '1' OR (wLastStatusBPlay ='6' AND wLastStatusPlace='2') OR wLastStatusBPlay = '9' THEN '1' 
						WHEN wLastStatusBPlay BETWEEN 2 AND 5 OR (wLastStatusBPlay ='6' AND wLastStatusPlace='1') THEN '2'
						WHEN wLastStatusBPlay = '10' THEN '3'
						WHEN wLastStatusBPlay = '11' THEN '4' 
                        ELSE '1' END,
			wCompCommRate = @sBPlayCompCommRate,
			wCompDrinkRate = @sBPlayCompDrinkRate, 
			wCompDiscountRebateRate = @sBPlayCompDiscountRebateRate,
            --wIsMainIntroduce = @sDtlIsMainIntroduce,
			wLastSeqNo = ISNULL(otd.wLastSeqNo, 0)
		FROM
			eBPlayTran ot
		LEFT JOIN
			cteUpdateHeader otd ON ot.RowID = otd.wBPlayTranRID
		WHERE
			ot.RowID = @sBPlayTranRID
            
        -- When ot.wStatus updated to 1 CALL SP TO REMOVE SIOU & 凍結存款 -------------------------------------------
        
        -- END When ot.wStatus updated to 1 CALL SP TO REMOVE SIOU & 凍結存款 ---------------------------------------
        
		-- END UPDATE HEADER ----------------------------------------------------------------------------------------

   -- Update eBPlayTranDtlInOut

     SELECT @pRtnCode = -1, @pErrMessage = 'EEE' 
   
		IF (SELECT COUNT(*) FROM #sBPlayTranDtlInOut) > 0 BEGIN
   				--- New
				INSERT INTO eBPlayTranDtlInOut

					( wBPlayTranDtlRID, wCurDateTime, wInOutType, wAmount,wCustFxRate,wCustFxRateDiv, wCustToCompFxRate, wCustToCompFxRateDiv,
					  wCustToBPlaySiteFxRate, wCustToBPlaySiteFxRateDiv, wExpType, wRemark, wUpdBy, wUpdDt,
					  wCustomerRID,wCustExtID,wCustExtName,wRefNo)

				SELECT @sBPlayTranDtlRID, GETDATE(), wInOutType,  wAmount,wCustFxRate,wCustFxRateDiv, wCustToCompFxRate, wCustToCompFxRateDiv,
					   wCustToBPlaySiteFxRate, wCustToBPlaySiteFxRateDiv, wExpType, wRemark, wUpdBy, GETDATE(),
					   @sCustomerRID,wCustExtID,wCustExtID,@sBPlayTranRefNo
					FROM #sBPlayTranDtlInOut WHERE wRecordState = 0

				--- Update
				UPDATE 
					eFTD 
				SET 
					 wBPlayTranDtlRID=tFTD.wBPlayTranDtlRID,  
					 wInOutType=tFTD.wInOutType, 
					 wExpType =tFTD.wExpType,
					 wAmount=tFTD.wAmount, 
					 wCustFxRate=tFTD.wCustFxRate, 
					 wCustFxRateDiv=tFTD.wCustFxRateDiv, 
					 wCustToCompFxRate=tFTD.wCustToCompFxRate, 
					 wCustToCompFxRateDiv=tFTD.wCustToCompFxRateDiv, 
					 wCustToBPlaySiteFxRate=tFTD.wCustToBPlaySiteFxRate, 
					 wCustToBPlaySiteFxRateDiv=tFTD.wCustToBPlaySiteFxRateDiv, 
					 wRemark=tFTD.wRemark,
					 wCustomerRID = tFTD.wCustomerRID,
					 wCustExtID =  tFTD.wCustExtID,
					 wCustExtName =   tFTD.wCustExtName,
					 wUpdBy=tFTD.wUpdBy, 
					 wUpdDt=tFTD.wUpdDt
				FROM 
					eBPlayTranDtlInOut AS eFTD inner join #sBPlayTranDtlInOut AS tFTD ON eFTD.RowID=tFTD.RowID and tFTD.wRecordState=1 

				----- Delete

				DELETE FROM eBPlayTranDtlInOut WHERE rowID in (SELECT rowId FROM #tmpDeletedBPlayTranDtlInOut )
				
		END


   SELECT @pRtnCode = -1, @pErrMessage = 'E' ;

        -- eBPlayTranComp & Admin Mode ----------------------------------------------------------------------------
		IF (@sBPlayTranDtlSeqNo <= 1 OR @sDtlIsAdminMode = 'Y') BEGIN

			-- Check Ratio if diff then update eRollTran and Recal
			DECLARE @pOrgRatio int, @pNewRatio int

			SELECT @pOrgRatio = wRatio + wShareRatio 
			FROM eBPlayTranAgent 
			WHERE wBPlayTranRID = @sBPlayTranRID
			AND wAgentCodeIn = (SELECT wAgentCodeIn FROM #sBPlayTranDtl)			

			-- Add Checking before delete eBPlayTranAgent
			if (select count(*) from #sBPlayTranAgent) > 0 begin
				DELETE eBPlayTranAgent WHERE wBPlayTranRID = @sBPlayTranRID
	
				DECLARE  @cuBPlayTranDtlRID bigint
				DECLARE cuBPlayTour CURSOR local static read_only		
				FOR 
					SELECT DISTINCT(RowID) FROM eBPlayTran WHERE RowID = @sBPlayTranRID 
				
				OPEN cuBPlayTour
				FETCH NEXT FROM cuBPlayTour INTO @cuBPlayTranDtlRID 
				WHILE (@@FETCH_STATUS = 0)
				BEGIN		
					 INSERT INTO 
    	    			eBPlayTranAgent(wBPlayTranRID, wAgentCodeIn, wParticipantName, wParticipantType, wRatio, wCommRate, wUpdBy, wUpdDt, wShareRatio)
        			SELECT 
						@cuBPlayTranDtlRID, (case when tmp.wParticipantName<>'' then '' else tmp.wAgentCodeIn end) , tmp.wParticipantName, tmp.wParticipantType, tmp.wRatio, tmp.wCommRate, tmp.wUpdBy, tmp.wUpdDt, tmp.wShareRatio
    				FROM 
        				#sBPlayTranAgent tmp	

					FETCH NEXT FROM cuBPlayTour INTO @cuBPlayTranDtlRID 
				END

				CLOSE cuBPlayTour
				DEALLOCATE cuBPlayTour
			end

			SELECT @pNewRatio = wRatio + wShareRatio 
			FROM eBPlayTranAgent 
			WHERE wBPlayTranRID = @sBPlayTranRID
			AND wAgentCodeIn = (SELECT wAgentCodeIn FROM #sBPlayTranDtl)

			IF	(@pOrgRatio != @pNewRatio) BEGIN
				IF (SELECT COUNT(*) FROM eRollTranDtlBPlay WHERE wBPlayTranRefNo = @sBPlayTranRefNo) > 0 BEGIN
				UPDATE eRollTran 
				SET wShowType = CASE WHEN @pNewRatio = 0 THEN 'BX' ELSE 'B' END 
				WHERE wTranNo IN (SELECT wTranNo FROM eRollTranDtlBPlay WHERE wBPlayTranRefNo = @sBPlayTranRefNo)

				--ReCal
				DECLARE @pFRollDateTime	AS DATETIME,
				@pRtdCompNo		AS INT,
				@pwAgentCodeIn AS VARCHAR(14)

				SELECT 
					@pFRollDateTime = wRollDateTime,
					@pRtdCompNo		= wCompNo,
					@pwAgentCodeIn	= wAgentCodeIn
				FROM
					eRollTranDtl rtd WITH (NOLOCK)
				INNER JOIN
					dbo.eRollTranDtlBPlay rtdb WITH (NOLOCK) ON rtdb.wTranNo = rtd.wTranNo
				WHERE 
					wBPlayTranRefNo = @sBPlayTranRefNo
				and
					wSeqNo = '1'

				exec [util].[spzRecalRollTranDailyAndMonthlyBal] @pFRollDateTime, @pRtdCompNo, @pwAgentCodeIn , 1

				END
			END
        END

	 SELECT @pRtnCode = -1, @pErrMessage = 'F';
	 
	

	 SELECT @pRtnCode = -1, @pErrMessage = 'G';
        
        SET @pRtnCode = 0;
      
		IF (isnull(@sBPlayTranRID,'') != '' )
		BEGIN
		  SET @pErrMessage = @sBPlayTranDtlRID;
		   --SELECT @pRtnCode = -1, @pErrMessage = 'H';
		END
		ELSE IF (isnull(@sBPlayTranRID,'') = '' )
		BEGIN
			 SET @pRtnCode = -1;
			 SET @pErrMessage = 'Tour ' + convert(VARCHAR(18),@sBPlayTourNo) + ' does not exists';
		END
	    --drop table #tempBPlayTourDtl

		
		COMMIT TRAN tranBPlayTranDtl

	TOUR_NO_EXIST_LABEL:

	if (@pErrMessage = 'EXIST')
	BEGIN
		 SET @pRtnCode = -1;
		 SET @pErrMessage = 'Tour ' + convert(VARCHAR(18),@sBPlayTourNo) + ' already exists';
	END
	ELSE
	BEGIN
		 SET @pRtnCode = 0;
	END

	NO_CUST_EXIST_LABEL:

	if (@pErrMessage = 'NOCUSTEXIST')
	BEGIN
		SET @pRtnCode = -1;
		SET @pErrMessage = 'Tour ' + convert(VARCHAR(18),@sBPlayTourNo) + ' does not have any customers';
	END
	ELSE
	BEGIN
		 SET @pRtnCode = 0;
	END

	
    END TRY
	BEGIN CATCH
	
	--/*
	
    	DECLARE @sA NVARCHAR(50);
        SET @sA = CAST(@@trancount AS NVARCHAR(10)) + ':' + CAST(XACT_STATE() AS NVARCHAR(10));
		IF XACT_STATE() != 0 AND @@trancount > 0 BEGIN
        	ROLLBACK TRANSACTION;
        END

		DECLARE @vLogInfo NVARCHAR(MAX), @sProc NVARCHAR(100)
        DECLARE @sRtnCodeLog INT;
        DECLARE @sErrMessageLog NVARCHAR(MAX)
		SET @vLogInfo = '<SessionInfo: ' + fns.ToString(@pSessionInfo) + '>'
    	SELECT @sProc = OBJECT_NAME(@@PROCID)
		SET @pRtnCode = -1;
		SET @pErrMessage = 'UNHANDLED_EXCEPTION';
		
		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProc, @vLogInfo, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
        SET @pErrMessage += 'LOG: ' + CAST(@sRtnCodeLog AS NVARCHAR(5)) + @sErrMessageLog
    
    END CATCH

    -- Create Settle Record
    /*
    IF @sIsNewBPlayTran = 1 AND FALSE 
	BEGIN
	    DECLARE 
		   	@sSettleRtnCode		INT,
        	@sSettleErrMsg		NVARCHAR(2000)
		EXEC [spa].[eBPlaySettleProcess] @sBPlayTranRID, 'N', @sSettleRtnCode OUTPUT, @sSettleErrMsg OUTPUT
    END
    */
    -- END Create Settle Record

    -- Clean XML document In db
    EXEC sp_xml_removedocument @sDocHandleBPlayTranDtl
    EXEC sp_xml_removedocument @sDocHandleBPlayTranAgent
    
	if object_id('tempdb..#sBPlayTranDtl') is not null
		drop table #sBPlayTranDtl
	if object_id('tempdb..#sBPlayTranAgent') is not null
		drop table #sBPlayTranAgent
	if object_id('tempdb..#sBPlayTranDtlInOut') is not null
		drop table #sBPlayTranDtlInOut
	if object_id('tempdb..#tmpDeletedBPlayTranDtlInOut') is not null
		drop table #tmpDeletedBPlayTranDtlInOut



END



GO

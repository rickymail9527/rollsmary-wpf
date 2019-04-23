SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	/****102- eBPlayTranDtl ****/
	 CREATE PROCEDURE [spa].[SetBPlayTranDtl]
	(
	    @pXML		    XML,
	    @pActionType	CHAR(1), -- I/U/D
	    @pMainCompNo	INT,
	    @pNonceToken	VARCHAR(64), 
		@pRtnTable		CHAR(1),		-- Y | N
	    @pRtnRowID		BIGINT = 0 OUTPUT,
	    @pErrCode		INT = 0 OUTPUT,
	    @pErrMsg		NVARCHAR(200) OUTPUT
	)
	AS
	BEGIN
		SET NOCOUNT ON;
		DECLARE
	        @sThisTableName			VARCHAR(50) = 'eBPlayTranDtl', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRecCount				INT = 0,
	        @sRuningIndex			INT = 1,
	        @sRowID					BIGINT = 0,
	        @sDocHandle				INT,
			@sNow					DATETIME2 = dbo.fnUTC8Now()
	        
	    DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )
	        
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
	    
	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	    --  eBPlayTranDtl
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY wCurDateTime), 
	        *
	    INTO
	    	#sDataSet_SetBPlayTranDtl
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			--select dbo.fnGetAllFieldNameInTable('eBPlayTranDtl','','Y','N','N','tmp')
			RowID BIGINT, wBPlayTranRID BIGINT, wSeqNo INT, wCompNo INT, wCageCodeIn VARCHAR(14)
			, wCurDateTime DATETIME2, wDate DATE, wShift CHAR(1), wGunterID VARCHAR(30), wPeriodCodeIn VARCHAR(14)
			, wGameSite INT, wGameSiteTax NUMERIC(18, 4), wAgentCodeIn VARCHAR(14), wRollTranNo VARCHAR(14)
			, wCommType VARCHAR(5), wCommRate NUMERIC(18, 4), wDrinkRate NUMERIC(18, 4), wDiscountRebateRate NUMERIC(18, 4)
			, wTableName NVARCHAR(50), wPlayType VARCHAR(10), wRemark NVARCHAR(1000), wStatusPlace VARCHAR(5)
			, wStatusBPlay VARCHAR(5), wStatusSMS VARCHAR(5), wCapitalType VARCHAR(15), wCapital NUMERIC(18, 4)
			, wCapitalTemp NUMERIC(18, 4), wCapitalTempSMS NUMERIC(18, 4), wCapitalCurrCode VARCHAR(3), wCapitalFxRate NUMERIC(12, 6)
			, wCapitalFxRateDiv NUMERIC(12, 6), wCustAmount NUMERIC(18, 4), wCustCurrCode VARCHAR(3), wCustFxRate NUMERIC(12, 6)
			, wCustFxRateDiv NUMERIC(12, 6), wSettleCurrCode VARCHAR(3), wAmount NUMERIC(18, 4), wCapitalToCompFxRate NUMERIC(12, 6)
			, wCapitalToCompFxRateDiv NUMERIC(12, 6), wCustToCompFxRate NUMERIC(12, 6), wCustToCompFxRateDiv NUMERIC(12, 6)
			, wRolling NUMERIC(18, 4), wWinLoss NUMERIC(18, 4), wSendAgentSMS VARCHAR(1), wOpenBalance NUMERIC(18, 4), wOpenBalanceRemark NVARCHAR(500)
			, wStartBy BIGINT, wEndBy BIGINT, wUpdBy BIGINT, wUpdDt DATETIME2, wGunterLogin VARCHAR(30)
			, wGunterPassword VARCHAR(30), wExternalAgentCodeName NVARCHAR(100), wFollowStaff NVARCHAR(100)
			, wCapitalTempRemark NVARCHAR(100), wMainDailySeqNo INT, wOnTableCapitalAmt NUMERIC(18, 4), wExpense NUMERIC(18, 4)
			, wCashOut NUMERIC(18, 4), wCreditDay NUMERIC(18, 4), wAirTicketRebate NUMERIC(18, 4), wCustType CHAR(1), wTableCheckOutAmt NUMERIC(18, 4)
			, wAgentPaySettle CHAR(1), wChipCode VARCHAR(10), wAuthBy BIGINT, wRollAmount NUMERIC(18,4)
	    )
	    
	    -- better don't put everything within try, for example
	    -- getting mSysTable value
	    -- getting currency, period, mCompany ...
	    
	    BEGIN TRY
		    -- Try to make the transaction scope as small as possible to reduce locking
	
	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END
	        
	        IF @pActionType = 'I' BEGIN
				-- Set RowID by Sequence
				--UPDATE #sDataSet_SetBPlayTranDtl SET RowID = 0;
				--SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetBPlayTranDtl
				--WHILE @sRuningIndex <= @sRecCount BEGIN
				--	EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					
				--	UPDATE #sDataSet_SetBPlayTranDtl SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
	   --             SET @sRuningIndex = @sRuningIndex + 1;
				--END    		        
				
				-- MAIN Logic here, example here is inserting dataset to eBPlayTranDtl

				--Checking for duplicate record--------------------------------
				IF (SELECT COUNT(*) FROM #sDataSet_SetBPlayTranDtl ds 
				INNER JOIN eBPlayTranDtl btd 
				ON ds.wBPlayTranRID = btd.wBPlayTranRID
				AND ds.wSeqNo = btd.wSeqNo) > 0
				BEGIN
					SET @pErrCode = 9666;
					--RAISERROR ('Store Type invalid to insert', 16, 1);
					RAISERROR (N'記錄重覆', 16, 1);
				END 
				--------------------------------------------------------------------

				INSERT INTO 
					[dbo].[eBPlayTranDtl]( wBPlayTranRID, wSeqNo, wCompNo, wCageCodeIn, wCurDateTime, wDate, wShift
					, wGunterID, wPeriodCodeIn, wGameSite, wGameSiteTax, wAgentCodeIn, wRollTranNo
					, wCommType, wCommRate, wDrinkRate, wDiscountRebateRate, wTableName, wPlayType
					, wRemark, wStatusPlace, wStatusBPlay, wStatusSMS, wCapitalType, wCapital, wCapitalTemp
					, wCapitalTempSMS, wCapitalCurrCode, wCapitalFxRate, wCapitalFxRateDiv, wCustAmount
					, wCustCurrCode, wCustFxRate, wCustFxRateDiv, wSettleCurrCode, wAmount, wCapitalToCompFxRate
					, wCapitalToCompFxRateDiv, wCustToCompFxRate, wCustToCompFxRateDiv, wRolling, wWinLoss
					, wSendAgentSMS, wOpenBalance, wOpenBalanceRemark, wStartBy, wEndBy, wUpdBy, wUpdDt
					, wGunterLogin, wGunterPassword, wExternalAgentCodeName, wFollowStaff, wCapitalTempRemark
					, wMainDailySeqNo, wOnTableCapitalAmt, wExpense, wCashOut, wCreditDay, wAirTicketRebate
					, wCustType, wTableCheckOutAmt, wAgentPaySettle, wChipCode, wAuthBy, wRollAmount)
				SELECT
	            	-- Can use select dbo.fnGetAllFieldNameInTable('eBPlayTranDtl','','N','N','N','') to get below string
					wBPlayTranRID, wSeqNo, wCompNo, wCageCodeIn, wCurDateTime, wDate, wShift
					, wGunterID, wPeriodCodeIn, wGameSite, wGameSiteTax, wAgentCodeIn, wRollTranNo
					, wCommType, wCommRate, wDrinkRate, wDiscountRebateRate, wTableName, wPlayType
					, wRemark, wStatusPlace, wStatusBPlay, wStatusSMS, wCapitalType, wCapital, wCapitalTemp
					, wCapitalTempSMS, wCapitalCurrCode, wCapitalFxRate, wCapitalFxRateDiv, wCustAmount
					, wCustCurrCode, wCustFxRate, wCustFxRateDiv, wSettleCurrCode, wAmount, wCapitalToCompFxRate
					, wCapitalToCompFxRateDiv, wCustToCompFxRate, wCustToCompFxRateDiv, wRolling, wWinLoss
					, wSendAgentSMS, wOpenBalance, wOpenBalanceRemark, wStartBy, wEndBy, wUpdBy, wUpdDt = @sNow
					, wGunterLogin, wGunterPassword, wExternalAgentCodeName, wFollowStaff, wCapitalTempRemark
					, wMainDailySeqNo, wOnTableCapitalAmt, wExpense, wCashOut, wCreditDay, wAirTicketRebate
					, wCustType, wTableCheckOutAmt, wAgentPaySettle, wChipCode, wAuthBy, wRollAmount
				FROM
					#sDataSet_SetBPlayTranDtl

				UPDATE #sDataSet_SetBPlayTranDtl SET RowID = SCOPE_IDENTITY()


	        END
	        ELSE IF @pActionType = 'U' BEGIN
	        	-- Comment field(s) not allow to update
	        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
				UPDATE 
					ct
	            SET
	            	-- Can use select dbo.fnGetAllFieldNameInTable('eBPlayTranDtl','','N','N','Y','tmp') to get below string
					wBPlayTranRID = tmp.wBPlayTranRID, wSeqNo = tmp.wSeqNo, wCompNo = tmp.wCompNo, wCageCodeIn = tmp.wCageCodeIn
					, wCurDateTime = tmp.wCurDateTime, wDate = tmp.wDate, wShift = tmp.wShift, wGunterID = tmp.wGunterID
					, wPeriodCodeIn = tmp.wPeriodCodeIn, wGameSite = tmp.wGameSite, wGameSiteTax = tmp.wGameSiteTax
					, wAgentCodeIn = tmp.wAgentCodeIn, wRollTranNo = tmp.wRollTranNo, wCommType = tmp.wCommType, wCommRate = tmp.wCommRate
					, wDrinkRate = tmp.wDrinkRate, wDiscountRebateRate = tmp.wDiscountRebateRate, wTableName = tmp.wTableName
					, wPlayType = tmp.wPlayType, wRemark = tmp.wRemark, wStatusPlace = tmp.wStatusPlace, wStatusBPlay = tmp.wStatusBPlay
					, wStatusSMS = tmp.wStatusSMS, wCapitalType = tmp.wCapitalType, wCapital = tmp.wCapital, wCapitalTemp = tmp.wCapitalTemp
					, wCapitalTempSMS = tmp.wCapitalTempSMS, wCapitalCurrCode = tmp.wCapitalCurrCode, wCapitalFxRate = tmp.wCapitalFxRate
					, wCapitalFxRateDiv = tmp.wCapitalFxRateDiv, wCustAmount = tmp.wCustAmount, wCustCurrCode = tmp.wCustCurrCode
					, wCustFxRate = tmp.wCustFxRate, wCustFxRateDiv = tmp.wCustFxRateDiv, wSettleCurrCode = tmp.wSettleCurrCode
					, wAmount = tmp.wAmount, wCapitalToCompFxRate = tmp.wCapitalToCompFxRate, wCapitalToCompFxRateDiv = tmp.wCapitalToCompFxRateDiv
					, wCustToCompFxRate = tmp.wCustToCompFxRate, wCustToCompFxRateDiv = tmp.wCustToCompFxRateDiv, wRolling = tmp.wRolling
					, wWinLoss = tmp.wWinLoss, wSendAgentSMS = tmp.wSendAgentSMS, wOpenBalance = tmp.wOpenBalance, wOpenBalanceRemark = tmp.wOpenBalanceRemark
					, wStartBy = tmp.wStartBy, wEndBy = tmp.wEndBy, wUpdBy = tmp.wUpdBy, wUpdDt = @sNow, wGunterLogin = tmp.wGunterLogin
					, wGunterPassword = tmp.wGunterPassword, wExternalAgentCodeName = tmp.wExternalAgentCodeName, wFollowStaff = tmp.wFollowStaff
					, wCapitalTempRemark = tmp.wCapitalTempRemark, wMainDailySeqNo = tmp.wMainDailySeqNo, wOnTableCapitalAmt = tmp.wOnTableCapitalAmt
					, wExpense = tmp.wExpense, wCashOut = tmp.wCashOut, wCreditDay = tmp.wCreditDay, wAirTicketRebate = tmp.wAirTicketRebate
					, wCustType = tmp.wCustType, wTableCheckOutAmt = tmp.wTableCheckOutAmt, wAgentPaySettle = tmp.wAgentPaySettle, wChipCode = tmp.wChipCode, wAuthBy = tmp.wAuthBy, wRollAmount = tmp.wRollAmount
	            FROM
	            	[dbo].[eBPlayTranDtl] ct 
	            INNER JOIN
	            	#sDataSet_SetBPlayTranDtl tmp ON ct.RowID = tmp.RowID
	        END
	        ELSE IF @pActionType = 'D' BEGIN
	        	--DELETE [dbo].[eBPlayTranDtl] WHERE RowID IN (SELECT RowID FROM #sDataSet_SetBPlayTranDtl);
	        	-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
	            SET @pErrCode = 1;
				RAISERROR ('Deleted operation is not allowed', 16, 1);
	        END
	
			-- Return RowID affected
			IF @pRtnTable = 'Y' BEGIN
				SELECT
					@pRtnRowID = RowID
				FROM
	        		#sDataSet_SetBPlayTranDtl
				
				SELECT
	        		RowID = RowID
				FROM
	        		#sDataSet_SetBPlayTranDtl
			END
			ELSE
			BEGIN
				SELECT
					@pRtnRowID = RowID
				FROM
	        		#sDataSet_SetBPlayTranDtl
			END
	
	        IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        	COMMIT
	        END
			
	    END TRY
	    BEGIN CATCH
			DECLARE 
	        	@sErrorNum INT, 
	            @sCatchErrorMessage NVARCHAR(4000), 
	            @xstate INT,
	            @sProcedureName VARCHAR(100),
	            @sRtnCodeLog INT,
	            @sErrMessageLog NVARCHAR(4000)
	        
			SELECT 
	        	@sErrorNum = ERROR_NUMBER(), 
	            @sCatchErrorMessage = ERROR_MESSAGE(), 
	            @xstate = XACT_STATE(), 
	            @sProcedureName = OBJECT_NAME(@@PROCID)
			
	        IF ISNULL(@pErrCode, 0) = 0 BEGIN
	        	SET @pErrCode = 999;
	        END
	        SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
			
	        IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
				-- transaction created within this sp
	            ROLLBACK;
			END
	        
	        -- Write Log
	  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	    END CATCH
	
	    EXEC sp_xml_removedocument @sDocHandle
	END
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	/****142- eFBPlayTranDtl ****/
	 CREATE PROCEDURE [spa].[SetFBPlayTranDtl]
	(
	    @pXML		    XML,
	    @pActionType	CHAR(1), -- I/U/D
	    @pMainCompNo	INT,
	    @pNonceToken	VARCHAR(64), 
	    @pErrCode		INT = 0 OUTPUT,
	    @pErrMsg		NVARCHAR(200) OUTPUT
	)
	AS
	BEGIN
		SET NOCOUNT ON;
		DECLARE
	        @sThisTableName			VARCHAR(50) = 'eFBPlayTranDtl', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRecCount				INT = 0,
	        @sRuningIndex			INT = 1,
	        @sRowID					BIGINT = 0,
	        @sDocHandle				INT
	        
	    DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )
	        
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
	    
	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	    --  eFBPlayTranDtl
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY wCurDateTime), 
	        *
	    INTO
	    	#sDataSet
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID bigint,wFBPlayTranRID bigint,wSeqNo int,wCompNo int,wCageCodeIn varchar(14),
	                    wCurDateTime datetime2(7),wDate date,wShift char(1),wGunterID varchar(30),wPeriodCodeIn varchar(14),
	                    wGameSite varchar(30),wGameSiteTax numeric(18, 4),wAgentCodeIn varchar(14),wRollTranNo varchar(14),wCommType varchar(5),
	                    wCommRate numeric(18, 4),wDrinkRate numeric(18, 4),wDiscountRebateRate numeric(18, 4),wTableName nvarchar(50),wPlayType varchar(10),
	                    wRemark nvarchar(1000),wStatusPlace char(1),wStatusFBPlay varchar(5),wStatusSMS char(1),wCapitalType varchar(15),
	                    wCapital numeric(18, 4),wCapitalTemp numeric(18, 4),wCapitalTempSMS numeric(18, 4),wCapitalCurrCode char(3),wCapitalFxRate numeric(12,6),
	                    wCapitalFxRateDiv numeric(12,6),wCustAmount numeric(12,6),wCustCurrCode char(3),wCustFxRate numeric(12,6),wCustFxRateDiv numeric(12,6),
	                    wSettleCurrCode char(3),wAmount numeric(18, 4),wCapitalToCompFxRate numeric(18, 4),wCapitalToCompFxRateDiv numeric(18, 4),wCustToCompFxRate numeric(18, 4),
	                    wCustToCompFxRateDiv numeric(12,6),wRolling numeric(18, 4),wWinLoss numeric(18, 4),wSendAgentSMS char(1),wOpenBalance numeric(18, 4),
	                    wOpenBalanceRemark nvarchar(500),wStartBy bigint,wEndBy bigint,wUpdBy bigint,wUpdDt datetime2(7),
	                    wGunterLogin varchar(30),wGunterPassword varchar(30),wExternalAgentCodeName nvarchar(100),wFollowStaff nvarchar(100),wCapitalTempRemark nvarchar(100),
	                    wMainDailySeqNo int,wOnTableCapitalAmt numeric(18, 4),wExpense numeric(18, 4),wCashOut numeric(18, 4),wCreditDay numeric(18, 4),
	                    wAirTicketRebate numeric(18, 4),wCustType char(1),wTableCheckOutAmt numeric(18, 4)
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
				UPDATE #sDataSet SET RowID = 0;
				SELECT @sRecCount = COUNT(*) FROM #sDataSet
				WHILE @sRuningIndex <= @sRecCount BEGIN
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					
					UPDATE #sDataSet SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
	                SET @sRuningIndex = @sRuningIndex + 1;
				END    		        
				
				-- MAIN Logic here, example here is inserting dataset to eFBPlayTranDtl
				INSERT INTO 
					[dbo].[eFBPlayTranDtl](RowID,wFBPlayTranRID,wSeqNo,wCompNo,wCageCodeIn,
	                    wCurDateTime,wDate,wShift,wGunterID,wPeriodCodeIn,
	                    wGameSite,wGameSiteTax,wAgentCodeIn,wRollTranNo,wCommType,
	                    wCommRate,wDrinkRate,wDiscountRebateRate,wTableName,wPlayType,
	                    wRemark,wStatusPlace,wStatusFBPlay,wStatusSMS,wCapitalType,
	                    wCapital,wCapitalTemp,wCapitalTempSMS,wCapitalCurrCode,wCapitalFxRate,
	                    wCapitalFxRateDiv,wCustAmount,wCustCurrCode,wCustFxRate,wCustFxRateDiv,
	                    wSettleCurrCode,wAmount,wCapitalToCompFxRate,wCapitalToCompFxRateDiv,wCustToCompFxRate,
	                    wCustToCompFxRateDiv,wRolling,wWinLoss,wSendAgentSMS,wOpenBalance,
	                    wOpenBalanceRemark,wStartBy,wEndBy,wUpdBy,wUpdDt,
	                    wGunterLogin,wGunterPassword,wExternalAgentCodeName,wFollowStaff,wCapitalTempRemark,
	                    wMainDailySeqNo,wOnTableCapitalAmt,wExpense,wCashOut,wCreditDay,
	                    wAirTicketRebate,wCustType,wTableCheckOutAmt)
				SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('eFBPlayTranDtl','','N','N','N','') to get below string
					RowID,wFBPlayTranRID,wSeqNo,wCompNo,wCageCodeIn,
	                    wCurDateTime,wDate,wShift,wGunterID,wPeriodCodeIn,
	                    wGameSite,wGameSiteTax,wAgentCodeIn,wRollTranNo,wCommType,
	                    wCommRate,wDrinkRate,wDiscountRebateRate,wTableName,wPlayType,
	                    wRemark,wStatusPlace,wStatusFBPlay,wStatusSMS,wCapitalType,
	                    wCapital,wCapitalTemp,wCapitalTempSMS,wCapitalCurrCode,wCapitalFxRate,
	                    wCapitalFxRateDiv,wCustAmount,wCustCurrCode,wCustFxRate,wCustFxRateDiv,
	                    wSettleCurrCode,wAmount,wCapitalToCompFxRate,wCapitalToCompFxRateDiv,wCustToCompFxRate,
	                    wCustToCompFxRateDiv,wRolling,wWinLoss,wSendAgentSMS,wOpenBalance,
	                    wOpenBalanceRemark,wStartBy,wEndBy,wUpdBy,wUpdDt,
	                    wGunterLogin,wGunterPassword,wExternalAgentCodeName,wFollowStaff,wCapitalTempRemark,
	                    wMainDailySeqNo,wOnTableCapitalAmt,wExpense,wCashOut,wCreditDay,
	                    wAirTicketRebate,wCustType,wTableCheckOutAmt
				FROM
					#sDataSet
	        END
	        ELSE IF @pActionType = 'U' BEGIN
	        	-- Comment field(s) not allow to update
	        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
				UPDATE 
					ct
	            SET
	            	-- Can use dbo.fnGetAllFieldNameInTable('eFBPlayTranDtl','','N','N','Y','tmp') to get below string
	wFBPlayTranRID = tmp.wFBPlayTranRID,wSeqNo = tmp.wSeqNo,wCompNo = tmp.wCompNo,wCageCodeIn = tmp.wCageCodeIn,wCurDateTime = tmp.wCurDateTime,
	                    wDate = tmp.wDate,wShift = tmp.wShift,wGunterID = tmp.wGunterID,wPeriodCodeIn = tmp.wPeriodCodeIn,wGameSite = tmp.wGameSite,
	                    wGameSiteTax = tmp.wGameSiteTax,wAgentCodeIn = tmp.wAgentCodeIn,wRollTranNo = tmp.wRollTranNo,wCommType = tmp.wCommType,wCommRate = tmp.wCommRate,
	                    wDrinkRate = tmp.wDrinkRate,wDiscountRebateRate = tmp.wDiscountRebateRate,wTableName = tmp.wTableName,wPlayType = tmp.wPlayType,wRemark = tmp.wRemark,
	                    wStatusPlace = tmp.wStatusPlace,wStatusFBPlay = tmp.wStatusFBPlay,wStatusSMS = tmp.wStatusSMS,wCapitalType = tmp.wCapitalType,wCapital = tmp.wCapital,
	                    wCapitalTemp = tmp.wCapitalTemp,wCapitalTempSMS = tmp.wCapitalTempSMS,wCapitalCurrCode = tmp.wCapitalCurrCode,wCapitalFxRate = tmp.wCapitalFxRate,wCapitalFxRateDiv = tmp.wCapitalFxRateDiv,
	                    wCustAmount = tmp.wCustAmount,wCustCurrCode = tmp.wCustCurrCode,wCustFxRate = tmp.wCustFxRate,wCustFxRateDiv = tmp.wCustFxRateDiv,wSettleCurrCode = tmp.wSettleCurrCode,
	                    wAmount = tmp.wAmount,wCapitalToCompFxRate = tmp.wCapitalToCompFxRate,wCapitalToCompFxRateDiv = tmp.wCapitalToCompFxRateDiv,wCustToCompFxRate = tmp.wCustToCompFxRate,wCustToCompFxRateDiv = tmp.wCustToCompFxRateDiv,
	                    wRolling = tmp.wRolling,wWinLoss = tmp.wWinLoss,wSendAgentSMS = tmp.wSendAgentSMS,wOpenBalance = tmp.wOpenBalance,wOpenBalanceRemark = tmp.wOpenBalanceRemark,
	                    wStartBy = tmp.wStartBy,wEndBy = tmp.wEndBy,wUpdBy = tmp.wUpdBy,wUpdDt = tmp.wUpdDt,wGunterLogin = tmp.wGunterLogin,
	                    wGunterPassword = tmp.wGunterPassword,wExternalAgentCodeName = tmp.wExternalAgentCodeName,wFollowStaff = tmp.wFollowStaff,wCapitalTempRemark = tmp.wCapitalTempRemark,wMainDailySeqNo = tmp.wMainDailySeqNo,
	                    wOnTableCapitalAmt = tmp.wOnTableCapitalAmt,wExpense = tmp.wExpense,wCashOut = tmp.wCashOut,wCreditDay = tmp.wCreditDay,wAirTicketRebate = tmp.wAirTicketRebate,
	                    wCustType = tmp.wCustType,wTableCheckOutAmt = tmp.wTableCheckOutAmt
	            FROM
	            	[dbo].[eFBPlayTranDtl] ct 
	            INNER JOIN
	            	#sDataSet tmp ON ct.RowID = tmp.RowID
	        END
	        ELSE IF @pActionType = 'D' BEGIN
	        	--DELETE [dbo].[eFBPlayTranDtl] WHERE RowID IN (SELECT RowID FROM #sDataSet);
	        	-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
	            SET @pErrCode = 1;
				RAISERROR ('Deleted operation is not allowed', 16, 1);
	        END
	
			-- Return RowID affected
			SELECT
	        	RowID = RowID
	        FROM
	        	#sDataSet
	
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

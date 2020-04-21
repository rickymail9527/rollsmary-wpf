SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	/****104- eBPlayTran ****/
	 CREATE PROCEDURE [spa].[SetBPlayTran]
	(
		/*
			版面 : B數, 電投
		*/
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
	        @sThisTableName			VARCHAR(50) = 'eBPlayTran', -- For RowID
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
	    
	    --  eBPlayTran
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY wCurDateTime), 
	        *
	    INTO
	    	#sDataSet_SetBPlayTran
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			--select dbo.fnGetAllFieldNameInTable('eBPlayTran','','Y','N','N','tmp')
			RowID BIGINT, wCompNo INT, wCageCodeIn VARCHAR(14), wCurDateTime DATETIME2, wDate DATE
			, wShift CHAR(1), wPeriodCodeIn VARCHAR(14), wRefNo VARCHAR(20), wSPIOURefNo VARCHAR(15)
			, wAgentCodeIn VARCHAR(14), wCustomerRID BIGINT, wCustCName NVARCHAR(50), wBPlayType VARCHAR(2)
			, wStatus CHAR(1), wStatusSMS CHAR(1), wCurrCode VARCHAR(3), wCapital NUMERIC(18, 4), wRolling NUMERIC(18, 4)
			, wWinLoss NUMERIC(18, 4), wStartDate DATE, wEndDate DATE, wLastSeqNo INT, wUpdBy BIGINT, wUpdDt DATETIME2
			, wCountryCode VARCHAR(10), wCustExtID VARCHAR(50), wCustExtName NVARCHAR(50), wCompCommRate NUMERIC(12, 6)
			, wCompDrinkRate NUMERIC(12, 6), wCompDiscountRebateRate NUMERIC(12, 6), wCapLimit CHAR(1), wGuarantor NVARCHAR(50)
			, wExchangeStatus CHAR(1), wCapLimitAmt NUMERIC(18, 4), wForeignType CHAR(1), wForeignCommRate NUMERIC(18, 4), wIsSecretPlay CHAR(1)
			, wIsMaxIOU CHAR(1), wStoreLocal NUMERIC(18, 4), wLocalFxRate NUMERIC(12, 6), wLocalFxRateDiff NUMERIC(12,6), wMaxIOUHoldAmt NUMERIC(18, 4)
			, wIsStoreLocal CHAR(1), wTelbSessionID VARCHAR(35), wTelebetRid BIGINT, wTelebetSessionID BIGINT, wExchangeCurrCode VARCHAR(3), wIOURtnDigit INT, wRollSource VARCHAR(15)
			, wIsDiffRate CHAR(1), wRateType CHAR(1), wSourceCurrCode VARCHAR(3), wRewardCommRate NUMERIC(18,4), wGuid VARCHAR(30)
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
				--UPDATE #sDataSet_SetBPlayTran SET RowID = 0;
				--SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetBPlayTran
				--WHILE @sRuningIndex <= @sRecCount BEGIN
				--	EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					
				--	UPDATE #sDataSet_SetBPlayTran SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
	   --             SET @sRuningIndex = @sRuningIndex + 1;
				--END    		        
				
				-- MAIN Logic here, example here is inserting dataset to eBPlayTran
				INSERT INTO 
					[dbo].[eBPlayTran](wCompNo,wCageCodeIn,wCurDateTime,wDate,wShift
						,wPeriodCodeIn,wRefNo,wSPIOURefNo,wAgentCodeIn,wCustomerRID,wCustCName,wBPlayType
						,wStatus,wStatusSMS,wCurrCode,wCapital,wRolling,wWinLoss,wStartDate,wEndDate
						,wLastSeqNo,wUpdBy,wUpdDt,wCountryCode,wCustExtID,wCustExtName,wCompCommRate
						,wCompDrinkRate,wCompDiscountRebateRate,wCapLimit,wGuarantor,wExchangeStatus
						,wCapLimitAmt,wForeignType,wForeignCommRate,wIsSecretPlay,wIsMaxIOU,wStoreLocal
						,wLocalFxRate,wLocalFxRateDiff,wMaxIOUHoldAmt,wIsStoreLocal,wTelbSessionID
						,wTelebetRid, wTelebetSessionID, wExchangeCurrCode, wIOURtnDigit, wRollSource
						,wIsDiffRate, wRateType, wSourceCurrCode, wRewardCommRate, wGuid
						)
				SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('eBPlayTran','','N','N','N','') to get below string
						wCompNo,wCageCodeIn,wCurDateTime,wDate,wShift
						,wPeriodCodeIn,wRefNo,wSPIOURefNo,wAgentCodeIn,wCustomerRID,wCustCName,wBPlayType
						,wStatus,wStatusSMS,wCurrCode,wCapital,wRolling,wWinLoss,wStartDate,wEndDate
						,wLastSeqNo,wUpdBy,wUpdDt = @sNow,wCountryCode,wCustExtID,wCustExtName,wCompCommRate
						,wCompDrinkRate,wCompDiscountRebateRate,wCapLimit,wGuarantor,wExchangeStatus
						,wCapLimitAmt,wForeignType,wForeignCommRate,wIsSecretPlay,wIsMaxIOU,wStoreLocal
						,wLocalFxRate,wLocalFxRateDiff,wMaxIOUHoldAmt,wIsStoreLocal,wTelbSessionID
						,wTelebetRid, wTelebetSessionID, ISNULL(wExchangeCurrCode,'HKD'), ISNULL(wIOURtnDigit, -2), ISNULL(wRollSource, '')
						,ISNULL(wIsDiffRate, 'N'), wRateType, wSourceCurrCode, wRewardCommRate, wGuid
				FROM
					#sDataSet_SetBPlayTran


				UPDATE #sDataSet_SetBPlayTran SET RowID = SCOPE_IDENTITY()

	        END
	        ELSE IF @pActionType = 'U' BEGIN
	        	-- Comment field(s) not allow to update
	        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
				UPDATE 
					ct
	            SET
	            	-- Can use select dbo.fnGetAllFieldNameInTable('eBPlayTran','','N','N','Y','tmp') to get below string
						 wCompNo = tmp.wCompNo, wCageCodeIn = tmp.wCageCodeIn, wCurDateTime = tmp.wCurDateTime, wDate = tmp.wDate
						 , wShift = tmp.wShift, wPeriodCodeIn = tmp.wPeriodCodeIn, wRefNo = tmp.wRefNo, wSPIOURefNo = tmp.wSPIOURefNo
						 , wAgentCodeIn = tmp.wAgentCodeIn, wCustomerRID = tmp.wCustomerRID, wCustCName = tmp.wCustCName, wBPlayType = tmp.wBPlayType
						 , wStatus = tmp.wStatus, wStatusSMS = tmp.wStatusSMS, wCurrCode = tmp.wCurrCode, wCapital = tmp.wCapital
						 , wRolling = tmp.wRolling, wWinLoss = tmp.wWinLoss, wStartDate = tmp.wStartDate, wEndDate = tmp.wEndDate
						 , wLastSeqNo = tmp.wLastSeqNo, wUpdBy = tmp.wUpdBy, wUpdDt = @sNow, wCountryCode = tmp.wCountryCode
						 , wCustExtID = tmp.wCustExtID, wCustExtName = tmp.wCustExtName, wCompCommRate = tmp.wCompCommRate, wCompDrinkRate = tmp.wCompDrinkRate
						 , wCompDiscountRebateRate = tmp.wCompDiscountRebateRate, wCapLimit = tmp.wCapLimit, wGuarantor = tmp.wGuarantor
						 , wExchangeStatus = tmp.wExchangeStatus, wCapLimitAmt = tmp.wCapLimitAmt, wForeignType = tmp.wForeignType
						 , wForeignCommRate = tmp.wForeignCommRate, wIsSecretPlay = tmp.wIsSecretPlay, wIsMaxIOU = tmp.wIsMaxIOU
						 , wStoreLocal = tmp.wStoreLocal, wLocalFxRate = tmp.wLocalFxRate, wLocalFxRateDiff = tmp.wLocalFxRateDiff
						 , wMaxIOUHoldAmt = tmp.wMaxIOUHoldAmt, wIsStoreLocal = tmp.wIsStoreLocal, wTelbSessionID = tmp.wTelbSessionID
						 , wTelebetRid = tmp.wTelebetRid, wTelebetSessionID = tmp.wTelebetSessionID
						 , wExchangeCurrCode = ISNULL(tmp.wExchangeCurrCode, ct.wExchangeCurrCode), wIOURtnDigit = ISNULL(tmp.wIOURtnDigit, ct.wIOURtnDigit)
						 , wRollSource = ISNULL(tmp.wRollSource, ct.wRollSource), wIsDiffRate = ISNULL(tmp.wIsDiffRate, ct.wIsDiffRate)
						 ,ct.wRateType =  tmp.wRateType, ct.wSourceCurrCode = tmp.wSourceCurrCode, ct.wRewardCommRate = tmp.wRewardCommRate, ct.wGuid = tmp.wGuid
	            FROM
	            	[dbo].[eBPlayTran] ct 
	            INNER JOIN
	            	#sDataSet_SetBPlayTran tmp ON ct.RowID = tmp.RowID
	        END
	        ELSE IF @pActionType = 'D' BEGIN
	        	--DELETE [dbo].[eBPlayTran] WHERE RowID IN (SELECT RowID FROM #sDataSet_SetBPlayTran);
	        	-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
	            SET @pErrCode = 1;
				RAISERROR ('Deleted operation is not allowed', 16, 1);
	        END
	
			-- Return RowID affected
			IF @pRtnTable = 'Y' BEGIN
				SELECT
					@pRtnRowID = RowID
				FROM
	        		#sDataSet_SetBPlayTran
				
				SELECT
	        		RowID = RowID
				FROM
	        		#sDataSet_SetBPlayTran
			END
			ELSE
			BEGIN
				SELECT
					@pRtnRowID = RowID
				FROM
	        		#sDataSet_SetBPlayTran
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

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	/****132- eFBPlayTran ****/
	 CREATE PROCEDURE [spa].[SetFBPlayTran]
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
	        @sThisTableName			VARCHAR(50) = 'eFBPlayTran', -- For RowID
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
	    
	    --  eFBPlayTran
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY wCurDateTime), 
	        *
	    INTO
	    	#sDataSet
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID bigint,wCompNo int,wCageCodeIn varchar(14),wCurDateTime datetime2(7),wDate datetime2(7),
	                    wShift char(1),wPeriodCodeIn varchar(14),wRefNo varchar(20),wSPIOURefNo varchar(15),wAgentCodeIn varchar(14),
	                    wCustomerRID bigint,wCustCName nvarchar(50),wFBPlayType varchar(2),wStatus char(1),wStatusSMS char(1),
	                    wCurrCode char(3),wCapital numeric(18, 4),wRolling numeric(18, 4),wWinLoss numeric(18, 4),wStartDate date,
	                    wEndDate date,wLastSeqNo int,wUpdBy bigint,wUpdDt datetime2(7),wCountryCode varchar(50),
	                    wCustExtID nvarchar(50),wCustExtName nvarchar(50),wCompCommRate numeric(18, 4),wCompDrinkRate numeric(18, 4),wCompDiscountRebateRate numeric(18, 4),
	                    wCapLimit char(1),wGuarantor nvarchar(50),wExchangeStatus char(1),wCapLimitAmt numeric(18, 4)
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
				
				-- MAIN Logic here, example here is inserting dataset to eFBPlayTran
				INSERT INTO 
					[dbo].[eFBPlayTran](RowID,wCompNo,wCageCodeIn,wCurDateTime,wDate,
	                    wShift,wPeriodCodeIn,wRefNo,wSPIOURefNo,wAgentCodeIn,
	                    wCustomerRID,wCustCName,wFBPlayType,wStatus,wStatusSMS,
	                    wCurrCode,wCapital,wRolling,wWinLoss,wStartDate,
	                    wEndDate,wLastSeqNo,wUpdBy,wUpdDt,wCountryCode,
	                    wCustExtID,wCustExtName,wCompCommRate,wCompDrinkRate,wCompDiscountRebateRate,
	                    wCapLimit,wGuarantor,wExchangeStatus,wCapLimitAmt)
				SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('eFBPlayTran','','N','N','N','') to get below string
					RowID,wCompNo,wCageCodeIn,wCurDateTime,wDate,
	                    wShift,wPeriodCodeIn,wRefNo,wSPIOURefNo,wAgentCodeIn,
	                    wCustomerRID,wCustCName,wFBPlayType,wStatus,wStatusSMS,
	                    wCurrCode,wCapital,wRolling,wWinLoss,wStartDate,
	                    wEndDate,wLastSeqNo,wUpdBy,wUpdDt,wCountryCode,
	                    wCustExtID,wCustExtName,wCompCommRate,wCompDrinkRate,wCompDiscountRebateRate,
	                    wCapLimit,wGuarantor,wExchangeStatus,wCapLimitAmt
				FROM
					#sDataSet
	        END
	        ELSE IF @pActionType = 'U' BEGIN
	        	-- Comment field(s) not allow to update
	        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
				UPDATE 
					ct
	            SET
	            	-- Can use dbo.fnGetAllFieldNameInTable('eFBPlayTran','','N','N','Y','tmp') to get below string
	wCompNo = tmp.wCompNo,wCageCodeIn = tmp.wCageCodeIn,wCurDateTime = tmp.wCurDateTime,wDate = tmp.wDate,wShift = tmp.wShift,
	                    wPeriodCodeIn = tmp.wPeriodCodeIn,wRefNo = tmp.wRefNo,wSPIOURefNo = tmp.wSPIOURefNo,wAgentCodeIn = tmp.wAgentCodeIn,wCustomerRID = tmp.wCustomerRID,
	                    wCustCName = tmp.wCustCName,wFBPlayType = tmp.wFBPlayType,wStatus = tmp.wStatus,wStatusSMS = tmp.wStatusSMS,wCurrCode = tmp.wCurrCode,
	                    wCapital = tmp.wCapital,wRolling = tmp.wRolling,wWinLoss = tmp.wWinLoss,wStartDate = tmp.wStartDate,wEndDate = tmp.wEndDate,
	                    wLastSeqNo = tmp.wLastSeqNo,wUpdBy = tmp.wUpdBy,wUpdDt = tmp.wUpdDt,wCountryCode = tmp.wCountryCode,wCustExtID = tmp.wCustExtID,
	                    wCustExtName = tmp.wCustExtName,wCompCommRate = tmp.wCompCommRate,wCompDrinkRate = tmp.wCompDrinkRate,wCompDiscountRebateRate = tmp.wCompDiscountRebateRate,wCapLimit = tmp.wCapLimit,
	                    wGuarantor = tmp.wGuarantor,wExchangeStatus = tmp.wExchangeStatus,wCapLimitAmt = tmp.wCapLimitAmt
	            FROM
	            	[dbo].[eFBPlayTran] ct 
	            INNER JOIN
	            	#sDataSet tmp ON ct.RowID = tmp.RowID
	        END
	        ELSE IF @pActionType = 'D' BEGIN
	        	--DELETE [dbo].[eFBPlayTran] WHERE RowID IN (SELECT RowID FROM #sDataSet);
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

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	CREATE PROCEDURE [spa].[SetCreditControlAppointment]
	(
		/*
			批額約見內容
		*/
		
	    @pXML		    XML,
	    @pActionType	CHAR(1), -- I/U/D
	    @pMainCompNo	INT,
	    @pNonceToken	VARCHAR(64), 
	    @pErrCode		INT = 0 OUTPUT,
	    @pErrMsg		NVARCHAR(200) OUTPUT,
		@pReturnRID		BIGINT OUTPUT
	)
	AS
	BEGIN
		SET NOCOUNT ON;
		DECLARE
	        @sThisTableName			VARCHAR(50) = 'eCreditControlAppointment', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRecCount				INT = 0,
	        @sRuningIndex			INT = 1,
	        @sRowID					BIGINT = 0,
	        @sDocHandle				INT,
			@sNow					DATETIME2
	       
		/*
	    DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )

		SELECT * FROM @sReturnRowID
		RETURN
		--*/ 
	        
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '', @sNow = dbo.fnUTC8Now() ;
	    
	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	    --  eCreditControlAppointment
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	        *
	    INTO
	    	#sDataSet_CreditAppointment
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID BIGINT, wSeq VARCHAR(26), wDate DATETIME2, wAgentCodeIn VARCHAR(14), wType VARCHAR(10), wAmount NUMERIC(18,4), wAppointmentContent NVARCHAR(2000), wUpdBy BIGINT, wUpdDt DATETIME2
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
				UPDATE #sDataSet_CreditAppointment SET RowID = 0;
				SELECT @sRecCount = COUNT(*) FROM #sDataSet_CreditAppointment
				WHILE @sRuningIndex <= @sRecCount BEGIN
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT

					UPDATE #sDataSet_CreditAppointment SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
					SET @sRuningIndex = @sRuningIndex + 1;
				END  			
				
				INSERT INTO 
					[dbo].[eCreditControlAppointment]
					(RowID, wSeq, wDate, wAgentCodeIn, wType, wAmount, wAppointmentContent, wUpdBy, wUpdDt)
				SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('mGift','','N','N','N','') to get below string
					RowID, CONCAT(format(wDate,'yyyyMMdd'), format(@sNow,'yyyyMMddHHmmssffff')), wDate, wAgentCodeIn, wType, wAmount, wAppointmentContent, wUpdBy, wUpdDt
				FROM
					#sDataSet_CreditAppointment

			END
			ELSE IF @pActionType = 'U' BEGIN

				UPDATE 
					ct
				SET
					RowID = tmp.RowID, wSeq = tmp.wSeq, wDate = tmp.wDate, wAgentCodeIn = tmp.wAgentCodeIn, 
					wType = tmp.wType, wAmount = tmp.wAmount, wAppointmentContent = tmp.wAppointmentContent, 
					wUpdBy = tmp.wUpdBy, wUpdDt = tmp.wUpdDt							
				FROM
	            	[dbo].[eCreditControlAppointment] ct 
				INNER JOIN
	            	#sDataSet_CreditAppointment tmp ON ct.RowID = tmp.RowID


			END
			--ELSE IF @pActionType = 'D' BEGIN

				--Delete mean update wExpireDate to now

				--UPDATE 
				--	ct
				--SET
				--	wStatus = 'T', wUpdBy = tmp.wUpdBy, wUpdDt = @sNow					
				--FROM
	   --         	[dbo].[eCreditControlAppointment] ct 
				--INNER JOIN
	   --         	#sDataSet_CreditAppointment tmp ON ct.RowID = tmp.RowID 

			--END

				
			-- Return RowID affected
            SELECT TOP 1 @pReturnRID = RowID
            FROM #sDataSet_CreditAppointment;
 				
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

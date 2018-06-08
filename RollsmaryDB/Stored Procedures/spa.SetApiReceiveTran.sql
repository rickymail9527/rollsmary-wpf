SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	CREATE PROCEDURE [spa].[SetApiReceiveTran]
	(
		/*
			API Key Table
		*/
		
	    @pXML		    XML,
	    @pActionType	CHAR(1), -- I/U/D
	    @pNonceToken	VARCHAR(64), 
	    @pErrCode		INT = 0 OUTPUT,
	    @pErrMsg		NVARCHAR(200) OUTPUT
	)
	AS
	BEGIN
		SET NOCOUNT ON;
		DECLARE
	        @sThisTableName			VARCHAR(50) = 'eApiReceiveTran', -- For RowID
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
	    
	    --  eGiftTran
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	        *
	    INTO
	    	#sDataSet_SetApiReceiveTran
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID BIGINT, wCurDateTime DATETIME2, wApiName VARCHAR(50), wCheckKey VARCHAR(200), wGuid VARCHAR(30)
	    )		
	    
	    -- better don't put everything within try, for example
	    -- getting mSysTable value
	    -- getting currency, period, mCompany ...
	    
	    BEGIN TRY
		    -- Try to make the transaction scope as small as possible to reduce locking
	
	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END

			--Checking

			IF (SELECT COUNT(*) FROM #sDataSet_SetApiReceiveTran ds
			INNER JOIN eApiReceiveTran ar
			ON ds.wApiName = ar.wApiName
			AND ds.wCheckKey = ar.wCheckKey) > 0
			BEGIN
				SET @pErrCode = '10006001';
				SET @pErrMsg = N'記錄已存在';
				RAISERROR (@pErrMsg, 16, 1);     
			END
	        
	        IF @pActionType = 'I' BEGIN		        
				
				-- MAIN Logic here, example here is inserting dataset to eGiftTran
				INSERT INTO 
					[dbo].[eApiReceiveTran](wCurDateTime, wApiName, wCheckKey, wGuid)
				SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('eApiReceiveTran','','N','N','N','') to get below string
					wCurDateTime, wApiName, wCheckKey, wGuid
				FROM
					#sDataSet_SetApiReceiveTran

				UPDATE #sDataSet_SetApiReceiveTran SET RowID = SCOPE_IDENTITY()
				
				----------------------------------------------------------------------------------------------------------------------------------------
	        END
	        ELSE IF @pActionType = 'U' BEGIN
				RAISERROR (N'No Update', 16, 1);
	        END
	        ELSE IF @pActionType = 'D' BEGIN
						
				RAISERROR (N'No Delete', 16, 1);
	        END
	
            SELECT  RowID = RowID
            FROM    #sDataSet_SetApiReceiveTran;
				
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
	  		EXEC spa.WriteErrorLog 99, 99, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	    END CATCH
	
	    EXEC sp_xml_removedocument @sDocHandle
	END

GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	Create PROCEDURE [spa].[SetGiftTran]
	(
		/*
			禮品管理
		*/
		
	    @pXML		    XML,
	    @pActionType	CHAR(1), -- I/U/D
	    @pMainCompNo	INT,
	    @pNonceToken	VARCHAR(64), 
		@pRtnTable		CHAR(1) ,		-- Y | N
	    @pErrCode		INT = 0 OUTPUT,
	    @pErrMsg		NVARCHAR(200) OUTPUT
	)
	AS
	BEGIN
		SET NOCOUNT ON;
		DECLARE
	        @sThisTableName			VARCHAR(50) = 'eGiftTran', -- For RowID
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
	    	#sDataSet_SetGiftTran
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID BIGINT, wCurDateTime DATETIME2, wAgentCodeIn VARCHAR(14), wEventDtlRid BIGINT, wGiftType VARCHAR(10), wGotValue NUMERIC(18,4), wUsedValue NUMERIC(18,4), wGiftRid BIGINT, wStatus CHAR(1), wUpdDt DATETIME2, wLastUpdDt DATETIME2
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
				UPDATE #sDataSet_SetGiftTran SET RowID = 0;
				SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetGiftTran
				WHILE @sRuningIndex <= @sRecCount BEGIN
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					
					UPDATE #sDataSet_SetGiftTran SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
	                SET @sRuningIndex = @sRuningIndex + 1;
				END    		        
				
				-- MAIN Logic here, example here is inserting dataset to eGiftTran
				INSERT INTO 
					[dbo].[eGiftTran](RowID, wCurDateTime, wAgentCodeIn, wEventDtlRid, wGiftType, wGotValue, wUsedValue, wGiftRid, wStatus, wUpdDt, wLastUpdDt)
				SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('eGiftTran','','N','N','N','') to get below string
					RowID, wCurDateTime, wAgentCodeIn, wEventDtlRid, wGiftType, wGotValue, wUsedValue, wGiftRid, wStatus, wUpdDt, wLastUpdDt
				FROM
					#sDataSet_SetGiftTran
				
				----------------------------------------------------------------------------------------------------------------------------------------
	        END
	        ELSE IF @pActionType = 'U' BEGIN
	        	-- Comment field(s) not allow to update
	        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
				UPDATE 
					ct
	            SET
	            	-- Can use dbo.fnGetAllFieldNameInTable('eGiftTran','','N','N','Y','tmp') to get below string
					RowID = tmp.RowID, wCurDateTime = tmp.wCurDateTime, wAgentCodeIn = tmp.wAgentCodeIn, wEventDtlRid = tmp.wEventDtlRid, wGiftType = tmp.wGiftType, wGotValue = tmp.wGotValue, wUsedValue = tmp.wUsedValue, wGiftRid = tmp.wGiftRid, wStatus = tmp.wStatus, wUpdDt = tmp.wUpdDt, wLastUpdDt = tmp.wLastUpdDt
	            FROM
	            	[dbo].[eGiftTran] ct 
	            INNER JOIN
	            	#sDataSet_SetGiftTran tmp ON ct.RowID = tmp.RowID
	        END
	        ELSE IF @pActionType = 'D' BEGIN
						
				UPDATE 
					ct
	            SET
					wStatus = 'T', wUpdBy = tmp.wUpdBy, wUpdDt = tmp.wUpdDt
	            FROM
	            	[dbo].[eGiftTran] ct 
	            INNER JOIN
	            	#sDataSet_SetGiftTran tmp ON ct.RowID = tmp.RowID
				----------------------------------------------------------------------------------------------------------------------------------------
	        END
	
			-- Return RowID affected
            IF @pRtnTable = 'Y'
            BEGIN
                SELECT  RowID = RowID
                FROM    #sDataSet_SetGiftTran;
            END;
				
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

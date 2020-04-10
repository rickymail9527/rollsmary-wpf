SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	CREATE PROCEDURE [spa].[SetEvent]
	(
		/*
			活動管理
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
	        @sThisTableName			VARCHAR(50) = 'eEvent', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRecCount				INT = 0,
	        @sRuningIndex			INT = 1,
	        @sRowID					BIGINT = 0,
	        @sDocHandle				INT,
			@sNow					datetime2 = dbo.fnUTC8Now()
	        
		DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )

	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
	    
	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	    --  eEvent
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	        *
	    INTO
	    	#sDataSet_SetEvent
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID BIGINT, wName NVARCHAR(100), wCurDateTime DATETIME2, wDeptRid BIGINT, wStartDate DATETIME2, wEndDate DATETIME2, wGiftExpireDt DATETIME2, wStatus CHAR(1), wUpdBy BIGINT, wUpdDt DATETIME2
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
				UPDATE #sDataSet_SetEvent SET RowID = 0;
				SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetEvent
				WHILE @sRuningIndex <= @sRecCount BEGIN
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					
					UPDATE #sDataSet_SetEvent SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
	                SET @sRuningIndex = @sRuningIndex + 1;
				END    		        
				
				-- MAIN Logic here, example here is inserting dataset to eEvent
				INSERT INTO 
					[dbo].[eEvent](RowID, wName, wCurDateTime, wDeptRid, wStartDate, wEndDate, wGiftExpireDt, wStatus, wUpdBy, wUpdDt)
				SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('eEvent','','N','N','N','') to get below string
					RowID, wName, @sNow, wDeptRid, wStartDate, wEndDate, wGiftExpireDt, wStatus, wUpdBy, @sNow
				FROM
					#sDataSet_SetEvent
				
				----------------------------------------------------------------------------------------------------------------------------------------
	        END
	        ELSE IF @pActionType = 'U' BEGIN
	        	-- Comment field(s) not allow to update
	        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
				UPDATE 
					ct
	            SET
	            	-- Can use dbo.fnGetAllFieldNameInTable('eEvent','','N','N','Y','tmp') to get below string
					RowID = tmp.RowID, wName = tmp.wName, wCurDateTime = tmp.wCurDateTime, wDeptRid = tmp.wDeptRid, wStartDate = tmp.wStartDate, wEndDate = tmp.wEndDate, wGiftExpireDt = tmp.wGiftExpireDt, wStatus = tmp.wStatus, wUpdBy = tmp.wUpdBy, wUpdDt = @sNow
	            FROM
	            	[dbo].[eEvent] ct 
	            INNER JOIN
	            	#sDataSet_SetEvent tmp ON ct.RowID = tmp.RowID
	        END
	        ELSE IF @pActionType = 'D' BEGIN
						
				UPDATE 
					ct
	            SET
					wStatus = 'T', wUpdBy = tmp.wUpdBy, wUpdDt = @sNow
	            FROM
	            	[dbo].[eEvent] ct 
	            INNER JOIN
	            	#sDataSet_SetEvent tmp ON ct.RowID = tmp.RowID
				----------------------------------------------------------------------------------------------------------------------------------------
	        END
	
			-- Return RowID affected
            IF @pRtnTable = 'Y'
            BEGIN
                SELECT RowID FROM #sDataSet_SetEvent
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

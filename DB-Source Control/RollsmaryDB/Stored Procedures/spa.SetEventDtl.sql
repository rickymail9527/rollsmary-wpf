SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	CREATE PROCEDURE [spa].[SetEventDtl]
	(
		/*
			活動管理
		*/
		
	    @pXML		    XML,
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
	        @sThisTableName			VARCHAR(50) = 'eEventDtl', -- For RowID
	    	@sBeginTranCount		INT = 0,
			@sLoopStart				INT = 1,
	        @sRowID					BIGINT = 0,
	        @sDocHandle				INT,
			@sNow					datetime2 = dbo.fnUTC8Now()
	        
	    DECLARE @sReturnRowID TABLE (
			tmpRowID BIGINT,
	    	RowID		BIGINT
	    )
	        
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
	    
	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	    --  eEventDtl
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	        *
	    INTO
	    	#sDataSet_SetEventDtl
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			tmpRowID BIGINT, RowID BIGINT, wCurDateTime DATETIME2, wEventRid BIGINT, wEventRuleRid BIGINT, wStatus CHAR(1), wUpdBy BIGINT, wUpdDt DATETIME2, RecordState VARCHAR(1)
	    )		
	    
	    -- better don't put everything within try, for example
	    -- getting mSysTable value
	    -- getting currency, period, mCompany ...
	    
	    BEGIN TRY
		    -- Try to make the transaction scope as small as possible to reduce locking
	
	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END
	        
			SET @sLoopStart = 1
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #sDataSet_SetEventDtl))
			BEGIN

				IF (SELECT RecordState FROM #sDataSet_SetEventDtl WHERE wRowNum = @sLoopStart) = 'I' BEGIN

					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT	       
				
					UPDATE ds SET ds.RowID = @sRowID FROM #sDataSet_SetEventDtl ds WHERE wRowNum = @sLoopStart

					INSERT INTO 
						[dbo].[eEventDtl](RowID, wCurDateTime, wEventRid, wEventRuleRid, wStatus, wUpdBy, wUpdDt)
					SELECT
						RowID, @sNow, wEventRid, wEventRuleRid, wStatus, wUpdBy, @sNow
					FROM
						#sDataSet_SetEventDtl 
					WHERE
						wRowNum = @sLoopStart
				
				----------------------------------------------------------------------------------------------------------------------------------------
				END
				ELSE IF (SELECT RecordState FROM #sDataSet_SetEventDtl where wRowNum = @sLoopStart) = 'U' BEGIN

					UPDATE 
						ct
					SET
						RowID = tmp.RowID, wCurDateTime = tmp.wCurDateTime, wEventRid = tmp.wEventRid, wEventRuleRid = tmp.wEventRuleRid, wStatus = tmp.wStatus, wUpdBy = tmp.wUpdBy, wUpdDt = @sNow
					FROM
	            		[dbo].[eEventDtl] ct 
					INNER JOIN
	            		#sDataSet_SetEventDtl tmp ON ct.RowID = tmp.RowID AND tmp.wRowNum = @sLoopStart

				END
				ELSE IF (SELECT RecordState FROM #sDataSet_SetEventDtl where wRowNum = @sLoopStart) = 'D' BEGIN
						
					UPDATE 
						ct
					SET
						wStatus = 'T', wUpdBy = tmp.wUpdBy, wUpdDt = @sNow
					FROM
	            		[dbo].[eEventDtl] ct 
					INNER JOIN
	            		#sDataSet_SetEventDtl tmp ON ct.RowID = tmp.RowID AND tmp.wRowNum = @sLoopStart
					----------------------------------------------------------------------------------------------------------------------------------------
				END

				Set @sLoopStart = @sLoopStart + 1
			END
	
			-- Return RowID affected
            IF @pRtnTable = 'Y'
            BEGIN
				SELECT tmpRowID,
					RowID
				FROM #sDataSet_SetEventDtl;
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

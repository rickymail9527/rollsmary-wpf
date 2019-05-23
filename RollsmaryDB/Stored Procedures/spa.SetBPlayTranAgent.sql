SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	/****103- eBPlayTranAgent ****/
	 CREATE PROCEDURE [spa].[SetBPlayTranAgent]
	(
	    @pXML		    XML,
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
	        @sThisTableName			VARCHAR(50) = 'eBPlayTranAgent', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRecCount				INT = 0,
	        @sRuningIndex			INT = 1,
	        @sRowID					BIGINT = 0,
	        @sDocHandle				INT,
			@sLoopStart				INT = 1,
			@sNow					DATETIME2 = dbo.fnUTC8Now()
	        
	    DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )
	        
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
	    
	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	    --  eBPlayTranAgent
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	        *
	    INTO
	    	#sDataSet_SetBPlayTranAgent
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID bigint,wBPlayTranRID bigint,wAgentCodeIn varchar(14),wParticipantName nvarchar(40),wParticipantType varchar(15),
	        wRatio numeric(18, 4),wCommRate numeric(18, 4),wUpdBy bigint,wUpdDt datetime2(7),wShareRatio numeric(18, 4), RecordState VARCHAR(1)
	    )
	    
	    
	    BEGIN TRY
		    -- Try to make the transaction scope as small as possible to reduce locking
	
	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END
	        
				SET @sLoopStart = 1
				WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #sDataSet_SetBPlayTranAgent))
				BEGIN

					IF (SELECT RecordState FROM #sDataSet_SetBPlayTranAgent WHERE wRowNum = @sLoopStart) = 'I'  BEGIN
						-- Set RowID by Sequence
						--UPDATE #sDataSet_SetBPlayTranAgent SET RowID = 0;
						--SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetBPlayTranAgent
						--WHILE @sRuningIndex <= @sRecCount BEGIN
						--	EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					
						--	UPDATE #sDataSet_SetBPlayTranAgent SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
						--	SET @sRuningIndex = @sRuningIndex + 1;
						--END    		        
				
						-- MAIN Logic here, example here is inserting dataset to eBPlayTranAgent
						INSERT INTO 
							[dbo].[eBPlayTranAgent](wBPlayTranRID,wAgentCodeIn,wParticipantName,wParticipantType,
								wRatio,wCommRate,wUpdBy,wUpdDt,wShareRatio)
						SELECT
	            			-- Can use dbo.fnGetAllFieldNameInTable('eBPlayTranAgent','','N','N','N','') to get below string
							wBPlayTranRID,wAgentCodeIn,wParticipantName,wParticipantType,
							wRatio,wCommRate,wUpdBy,wUpdDt = @sNow,wShareRatio
						FROM
							#sDataSet_SetBPlayTranAgent
						WHERE
							wRowNum = @sLoopStart
							
						
						UPDATE ds
						SET RowID = SCOPE_IDENTITY()
						FROM #sDataSet_SetBPlayTranAgent ds
						WHERE wRowNum = @sLoopStart                      



					END
					ELSE IF (SELECT RecordState FROM #sDataSet_SetBPlayTranAgent WHERE wRowNum = @sLoopStart) = 'U'  BEGIN
	        			-- Comment field(s) not allow to update
	        			-- For exmaple Here, wCashChip & wNNChip is not allowed to update
						UPDATE 
							ct
						SET
	            			-- Can use dbo.fnGetAllFieldNameInTable('eBPlayTranAgent','','N','N','Y','tmp') to get below string
								wBPlayTranRID = tmp.wBPlayTranRID,wAgentCodeIn = tmp.wAgentCodeIn,wParticipantName = tmp.wParticipantName
								,wParticipantType = tmp.wParticipantType,wRatio = tmp.wRatio,
								wCommRate = tmp.wCommRate,wUpdBy = tmp.wUpdBy,wUpdDt = @sNow,wShareRatio = tmp.wShareRatio
						FROM
	            			[dbo].[eBPlayTranAgent] ct 
						INNER JOIN
	            			#sDataSet_SetBPlayTranAgent tmp ON ct.RowID = tmp.RowID
						WHERE 
							wRowNum = @sLoopStart
					END
					ELSE IF (SELECT RecordState FROM #sDataSet_SetBPlayTranAgent WHERE wRowNum = @sLoopStart) = 'D'  BEGIN

						DELETE 
							ct 
						FROM 
							[dbo].[eBPlayTranAgent] ct 
						INNER JOIN
	            			#sDataSet_SetBPlayTranAgent tmp ON ct.RowID = tmp.RowID
						WHERE 
							wRowNum = @sLoopStart
					END
	  
					SET @sLoopStart = @sLoopStart + 1                  
	
				END
  
  
  				-- Return RowID affected
				IF @pRtnTable = 'Y' BEGIN
					SELECT
						@pRtnRowID = RowID
					FROM
	        			#sDataSet_SetBPlayTranAgent
				
					SELECT
	        			RowID = RowID
					FROM
	        			#sDataSet_SetBPlayTranAgent
				END
				ELSE
				BEGIN
					SELECT
						@pRtnRowID = RowID
					FROM
	        			#sDataSet_SetBPlayTranAgent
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

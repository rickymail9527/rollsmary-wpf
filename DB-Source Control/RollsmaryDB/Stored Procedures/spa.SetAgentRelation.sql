SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	 CREATE PROCEDURE [spa].[SetAgentRelation]
	(
	    @pXML		    XML,
	    @pMainCompNo	INT,
	    @pNonceToken	VARCHAR(64), 
	    @pErrCode		INT = 0 OUTPUT,
	    @pErrMsg		NVARCHAR(200) OUTPUT
	)
	AS
	BEGIN
		SET NOCOUNT ON;
		DECLARE
	        @sThisTableName			VARCHAR(50) = 'eAgentRelation', -- For RowID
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
		--select * from @sReturnRowID
	        
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
	    
	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    

	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	        *
	    INTO
	    	#sDataSet_SetAgentRelation
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			--select dbo.fnGetAllFieldNameInTable('eAgentRelation','','Y','N','N','tmp')
			RowID BIGINT, wCurDateTime DATETIME2, wCompNo INT, wCageCodeIn VARCHAR(14), wAgentCodeIn VARCHAR(14), 
			wRelateAgentCodeIn VARCHAR(14), wRelation VARCHAR(30), wUpdBy BIGINT, wUpdDt DATETIME2, wStatus CHAR(1), RecordState VARCHAR(1)
	    )
			    
	    BEGIN TRY
	
	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END
				        
				SET @sLoopStart = 1
				WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #sDataSet_SetAgentRelation))
				BEGIN

					IF (SELECT RecordState FROM #sDataSet_SetAgentRelation WHERE wRowNum = @sLoopStart) = 'I' BEGIN

				
						INSERT INTO 
							[dbo].[eAgentRelation](wCurDateTime, wCompNo, wCageCodeIn, wAgentCodeIn, wRelateAgentCodeIn, wRelation, wUpdBy, wUpdDt, wStatus)
						SELECT
								--select dbo.fnGetAllFieldNameInTable('eAgentRelation','','N','N','N','')    
								@sNow, wCompNo, wCageCodeIn, wAgentCodeIn, wRelateAgentCodeIn, wRelation, wUpdBy, @sNow, wStatus                

						FROM
							#sDataSet_SetAgentRelation 
						WHERE 
							wRowNum = @sLoopStart

					END
					ELSE IF (SELECT RecordState FROM #sDataSet_SetAgentRelation where wRowNum = @sLoopStart) = 'U' BEGIN

						UPDATE 
							ar
						SET
							--select dbo.fnGetAllFieldNameInTable('eAgentRelation','','N','N','Y','tmp')                      
							wCompNo = tmp.wCompNo, wCageCodeIn = tmp.wCageCodeIn, wAgentCodeIn = tmp.wAgentCodeIn, 
							wRelateAgentCodeIn = tmp.wRelateAgentCodeIn, wRelation = tmp.wRelation, wUpdBy = tmp.wUpdBy, 
							wUpdDt = @sNow					
						FROM
	            			[dbo].[eAgentRelation] ar 
						INNER JOIN
	            			#sDataSet_SetAgentRelation tmp ON tmp.wRowNum = @sLoopStart AND ar.RowID = tmp.RowID


					END
					ELSE IF (SELECT RecordState FROM #sDataSet_SetAgentRelation where wRowNum = @sLoopStart) = 'D' BEGIN

						--Delete mean update wExpireDate to now

						UPDATE 
							ar
						SET
							wStatus = 'T',wUpdBy = tmp.wUpdBy, wUpdDt = @sNow						
						FROM
	            			[dbo].[eAgentRelation] ar 
						INNER JOIN
	            			#sDataSet_SetAgentRelation tmp ON tmp.wRowNum = @sLoopStart AND ar.RowID = tmp.RowID

					END

					Set @sLoopStart = @sLoopStart + 1
	
				END


			-- Return RowID affected
			SELECT
	        	RowID = RowID
	        FROM
	        	#sDataSet_SetAgentRelation
	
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

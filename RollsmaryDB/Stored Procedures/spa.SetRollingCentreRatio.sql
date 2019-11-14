SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

	 CREATE PROCEDURE [spa].[SetRollingCentreRatio]
	(
	    @pXML		    XML,
	    @pMainCompNo	INT,
	    @pNonceToken	VARCHAR(64), 
	    @pErrCode		INT = 0 OUTPUT,
	    @pErrMsg		NVARCHAR(200) OUTPUT,
		@pRtnTable		CHAR(1) = 'N'
	)
	AS
	BEGIN
		SET NOCOUNT ON;
		DECLARE
	        @sThisTableName			VARCHAR(50) = 'eRollingCentreRatio', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRecCount				INT = 0,
	        @sRuningIndex			INT = 1,
	        @sRowID					BIGINT = 0,
	        @sDocHandle				INT,
			@sLoopStart				INT = 1,
			@sUpdDt					DATETIME2 = dbo.fnUTC8Now()
	        
	    DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )

		--DBML
		
		--SELECT RowID FROM @sReturnRowID
		--RETURN;
	        
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
	
	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML

		BEGIN TRY

			--  Set_SetUsrSMSTel
			SELECT
				wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
				*
			INTO
				#sDataSet_SetRollingCentreRatio
			FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
			WITH (
				RowID BIGINT,
				wBatchGuid varchar(30),
				wRollTypeCode varchar(5),
				wRollKey numeric(18,4),
				wRatio numeric(18,4),
				wRollKeyReal numeric(18,4),
				RecordStage VARCHAR(1)
			)
	
	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END
				        
				SET @sLoopStart = 1
				WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #sDataSet_SetRollingCentreRatio))
				BEGIN

					IF (SELECT RecordStage FROM #sDataSet_SetRollingCentreRatio WHERE wRowNum = @sLoopStart) = 'I' BEGIN
					
						EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT					
						
						INSERT INTO [dbo].[eRollingCentreRatio](
							RowID,
							wBatchGuid,
							wRollTypeCode,
							wRollKey,
							wRatio,
							wRollKeyReal)
						SELECT
							@sRowID,
							wBatchGuid,
							wRollTypeCode,
							wRollKey,
							wRatio,
							wRollKeyReal
						FROM
							#sDataSet_SetRollingCentreRatio dss
						WHERE 
							wRowNum = @sLoopStart

					END
					ELSE IF (SELECT RecordStage FROM #sDataSet_SetRollingCentreRatio where wRowNum = @sLoopStart) = 'U' BEGIN

       					--2017-12-13 #41019, OP#14874 Bug 戶口電話區號更改, 如果没有wCountryCode的话，用top 1
						UPDATE 
							ercd
						SET
							wBatchGuid = tmp.wBatchGuid,
							wRollTypeCode = tmp.wRollTypeCode,
							wRollKey = tmp.wRollKey,
							wRatio = tmp.wRatio,
							wRollKeyReal = tmp.wRollKeyReal
						FROM
	            			[dbo].[eRollingCentreRatio] ercd 
						INNER JOIN
	            			#sDataSet_SetRollingCentreRatio tmp ON tmp.wRowNum = @sLoopStart AND ercd.RowID = tmp.RowID


					END
					--ELSE IF (SELECT RecordState FROM #sDataSet_SetRollingCentreRatio where wRowNum = @sLoopStart) = 'D' BEGIN

					--	--Delete mean update wExpireDate to now

					--	DELETE eami
					--	FROM 							
	    --        			[dbo].[eRollingCentreRatio] eami 
					--	INNER JOIN
	    --        			#sDataSet_SetRollingCentreRatio tmp ON tmp.wRowNum = @sLoopStart AND eami.RowID = tmp.RowID

					--END

					Set @sLoopStart = @sLoopStart + 1
	
				END


			-- Return RowID affected
			IF (@pRtnTable = 'Y')
			BEGIN
				SELECT
	        		RowID = RowID
				FROM
	        		#sDataSet_SetRollingCentreRatio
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

			PRINT @sErrorNum
			PRINT @sCatchErrorMessage

	        IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
				-- transaction created within this sp
	            ROLLBACK;
			END
	        
	        -- Write Log
	  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	    END CATCH
	
	    EXEC sp_xml_removedocument @sDocHandle

		IF OBJECT_ID('tempdb..#sDataSet_SetRollingCentreRatio') IS NOT NULL 
			DROP TABLE #sDataSet_SetRollingCentreRatio
	END


GO

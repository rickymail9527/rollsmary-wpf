SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*賭場上下數詳細 spa.SetCompWinLossTranDtl*/
	 CREATE PROCEDURE [spa].[SetCompWinLossTran]
	(
	    @pXML		    XML,
	    @pMainCompNo	INT,
	    @pNonceToken	VARCHAR(64), 
		@pRtnTable		CHAR(1) = 'Y',
		@pRtnRowID		BIGINT = 0 OUTPUT,
	    @pErrCode		INT = 0 OUTPUT,
	    @pErrMsg		NVARCHAR(200) OUTPUT
	)
	AS
	BEGIN
		SET NOCOUNT ON;
		DECLARE
	        @sThisTableName			VARCHAR(50) = 'eCompWinLossTran', -- For RowID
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
		select * from @sReturnRowID
	        
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
	    
	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    

		--  SetUsrSMSGroupSet
		SELECT
		    wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
		    *
		INTO
		    #sDataSet_SetCompWinLossTran
		FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID BIGINT,wCompNo int, wCurDateTime datetime2(7), wDate date,
			wUpdBy bigint, wUpdDt datetime2(7), wCageCodeIn VARCHAR(14), RecordState VARCHAR(1)
		)
					    
	    BEGIN TRY
	
	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END
				        
				SET @sLoopStart = 1
				WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #sDataSet_SetCompWinLossTran))
				BEGIN

					IF (SELECT RecordState FROM #sDataSet_SetCompWinLossTran WHERE wRowNum = @sLoopStart) = 'I' BEGIN
					
						EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT					
				
						UPDATE #sDataSet_SetCompWinLossTran SET RowID = @sRowID WHERE wRowNum = @sLoopStart

						INSERT INTO 
							[dbo].[eCompWinLossTran]
						(
						    RowID,wCompNo,wCurDateTime,wDate,wUpdBy,wUpdDt,wCageCodeIn
						)
						SELECT
							RowID, wCompNo,wCurDateTime,wDate,wUpdBy,wUpdDt,wCageCodeIn
						FROM
							#sDataSet_SetCompWinLossTran 
						WHERE 
							wRowNum = @sLoopStart

					END
					ELSE IF (SELECT RecordState FROM #sDataSet_SetCompWinLossTran where wRowNum = @sLoopStart) = 'U' BEGIN

       				
						UPDATE 
							cwlt
						SET
							wCompNo = tmp.wCompNo,
							wCurDateTime = tmp.wCurDateTime,
							wDate = tmp.wDate,
							wUpdBy = tmp.wUpdBy,
							wUpdDt = tmp.wUpdDt,
							wCageCodeIn = tmp.wCageCodeIn
						FROM
	            			[dbo].[eCompWinLossTran] cwlt
						INNER JOIN
	            			#sDataSet_SetCompWinLossTran tmp ON tmp.wRowNum = @sLoopStart AND cwlt.RowID = tmp.RowID


					END
					ELSE IF (SELECT RecordState FROM #sDataSet_SetCompWinLossTran where wRowNum = @sLoopStart) = 'D' BEGIN

						--Delete mean update wExpireDate to now

						DELETE cwlt
						FROM 							
	            			[dbo].[eCompWinLossTran] cwlt 
						INNER JOIN
	            			#sDataSet_SetCompWinLossTran tmp ON tmp.wRowNum = @sLoopStart AND cwlt.RowID = tmp.RowID

					END

					Set @sLoopStart = @sLoopStart + 1
	
				END


			-- Return RowID affected
			SELECT
				@pRtnRowID = RowID
			FROM
        		#sDataSet_SetCompWinLossTran
			IF (@pRtnTable = 'Y')
			BEGIN
				SELECT
	        		RowID = RowID
				FROM
	        		#sDataSet_SetCompWinLossTran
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

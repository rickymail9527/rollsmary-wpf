SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetKPIReturnMCommSet] (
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
	        @sThisTableName			VARCHAR(50) = 'eReturnMCommSet', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRowID					BIGINT = 0,
	        @sDocHandle				INT,
			@sLoopStart				INT = 1,
			@sUpdDt					DATETIME2 = dbo.fnUTC8Now()
	        
	    DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )
		--RETURN SELECT * from @sReturnRowID
	        
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
	    
	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML

	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	        *
	    INTO
	    	#sDataSet_SetEReturnMCommSet
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID bigint,
			wYearMth VARCHAR(6),
			wRole VARCHAR(30),
			wCommRate NUMERIC(9,4),
			wStatus varchar(1),
			wUpdBy bigint,
			wUpdDt datetime2(7),
			wGroupID varchar(15),
			RecordState VARCHAR(1)
	    )
		    
	    BEGIN TRY
	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END
				        
				SET @sLoopStart = 1
				WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #sDataSet_SetEReturnMCommSet))
				BEGIN
					IF (SELECT RecordState FROM #sDataSet_SetEReturnMCommSet WHERE wRowNum = @sLoopStart) = 'I' 
					BEGIN

					IF (SELECT COUNT(*) FROM eReturnMCommSet WHERE wYearMth IN (SELECT wYearMth FROM #sDataSet_SetEReturnMCommSet WHERE wRowNum = @sLoopStart) AND wStatus = 'A' ) > 0
					BEGIN
						SET @pErrCode = 1;
						RAISERROR (N'不可新增原有年份月份RECORD', 16, 1);		
					END
					
					DECLARE @year INT;
					DECLARE @month INT;

					SELECT @year = CONVERT(INT,SUBSTRING(wYearMth,1,4)), @month = CONVERT(INT,SUBSTRING(wYearMth,5,2)) FROM #sDataSet_SetEReturnMCommSet WHERE wRowNum = @sLoopStart

					IF (@year < YEAR(GETDATE()))
					BEGIN
						SET @pErrCode = 1;
						RAISERROR (N'不可輸入年份月份小於今天', 16, 1);		
					END

					IF (@year = YEAR(GETDATE()) and @month <= MONTH(GETDATE()))
					BEGIN
						SET @pErrCode = 1;
						RAISERROR (N'不可輸入年份月份小於今天', 16, 1);		
					END


						--IF (SELECT COUNT(*) FROM [dbo].[eReturnMCommSet] rmcs INNER JOIN #sDataSet_SetEReturnMCommSet cs ON rmcs.wYearMth = cs.wYearMth WHERE cs.wRowNum = @sLoopStart) = 0
						--BEGIN
							INSERT INTO [dbo].[eReturnMCommSet](wYearMth,wRole,wCommRate,wStatus,wUpdBy,wUpdDt, wGroupID)
							SELECT wYearMth,wRole,wCommRate,wStatus,wUpdBy,wUpdDt, wGroupID
							FROM #sDataSet_SetEReturnMCommSet 
							WHERE wRowNum = @sLoopStart
						--END
						--ELSE
      --                  BEGIN
							--UPDATE rcs
							--SET rcs.wStatus = 'T'
							--,rcs.wUpdBy = cs.wUpdBy
							--,rcs.wUpdDt = @sUpdDt
							--FROM [dbo].[eReturnMCommSet] rcs 
							--INNER JOIN #sDataSet_SetEReturnMCommSet cs 
							--ON cs.wYearMth = rcs.wYearMth 
							--WHERE cs.wRowNum = @sLoopStart
							--AND rcs.wStatus = 'A'

							--INSERT INTO [dbo].[eReturnMCommSet](wYearMth,wRole,wCommRate,wStatus,wUpdBy,wUpdDt)
							--SELECT wYearMth,wRole,wCommRate,wStatus,wUpdBy,wUpdDt
							--FROM #sDataSet_SetEReturnMCommSet 
							--WHERE wRowNum = @sLoopStart
						--END
                       END
					ELSE IF (SELECT RecordState FROM #sDataSet_SetEReturnMCommSet where wRowNum = @sLoopStart) = 'U' BEGIN
						UPDATE 
							rcs
						SET
							wYearMth = ercs.wYearMth,
							wRole = ercs.wRole,
							wCommRate = ercs.wCommRate,
							wStatus = ercs.wStatus,
							wUpdBy = ercs.wUpdBy,
							wUpdDt = @sUpdDt,
							wGroupID = ercs.wGroupID
						FROM
							eReturnMCommSet rcs INNER JOIN #sDataSet_SetEReturnMCommSet ercs ON rcs.RowID = ercs.RowID
					END
					ELSE IF (SELECT RecordState FROM #sDataSet_SetEReturnMCommSet where wRowNum = @sLoopStart) = 'D' BEGIN
						UPDATE 
							a
						SET
							wStatus = 'T'
						FROM
							eReturnMCommSet a INNER JOIN #sDataSet_SetEReturnMCommSet b ON a.RowID = b.RowID
					END

					Set @sLoopStart = @sLoopStart + 1
	
				END
			-- Return RowID affected
			SELECT
	        	RowID = RowID
	        FROM
	        	#sDataSet_SetEReturnMCommSet

	        IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        	COMMIT
	        END

			RETURN 0
			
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

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetTelebetCommSet]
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
	        @sThisTableName			VARCHAR(50) = 'TelebetCommSet', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRowID					BIGINT = 0,
	        @sDocHandle				INT,
			@sLoopStart				INT = 1,
			@sUpdDt					DATETIME2 = dbo.fnUTC8Now()
	        
	    DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )
	  --   select * from @sReturnRowID
	  --    RETURN;
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
	    
	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
		CREATE TABLE #sDataSet_SetTelebetCommSet(
			wRowNum BIGINT,
			RowID bigint,
			CompNo int,
			YearMth varchar(6),
			CapitalType varchar(15),											 
	        CurrCode varchar(3),
			AgentRatio numeric(18, 4),
	        ShareRatio numeric(18, 4),
			CommRate numeric(18, 4),	   										  
			ConsumeRate numeric(18, 4), 
			EffectDt datetime2(7),
			ExpireDt datetime2(7),
			UpdBy bigint,
	        UpdDt datetime2(7),
			RecordState VARCHAR(1)
		)
			INSERT INTO #sDataSet_SetTelebetCommSet
			(
			    wRowNum,
			    RowID,
			    CompNo,
			    YearMth,
			    CapitalType,
			    CurrCode,
			    AgentRatio,
			    ShareRatio,
			    CommRate,
			    ConsumeRate,
			    EffectDt,
			    ExpireDt,
			    UpdBy,
			    UpdDt,
			    RecordState
			)
		
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	        RowID,
            CompNo,
            YearMth,
            CapitalType,
            CurrCode,
            AgentRatio,
            ShareRatio,
            CommRate,
            ConsumeRate,
            EffectDt,
            ExpireDt,
            UpdBy,
            UpdDt,
            RecordState
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID bigint,
			CompNo int,
			YearMth varchar(6),
			CapitalType varchar(15),											 
	        CurrCode varchar(3),
			AgentRatio numeric(18, 4),
	        ShareRatio numeric(18, 4),
			CommRate numeric(18, 4),	   										  
			ConsumeRate numeric(18, 4), 
			EffectDt datetime2(7),
			ExpireDt datetime2(7),
			UpdBy bigint,
	        UpdDt datetime2(7),
			RecordState VARCHAR(1)
	    )

			    
	    BEGIN TRY
	
	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END
				        
				SET @sLoopStart = 1
				WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #sDataSet_SetTelebetCommSet))
				BEGIN

					IF (SELECT RecordState FROM #sDataSet_SetTelebetCommSet WHERE wRowNum = @sLoopStart) = 'I' BEGIN


						--EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT					
				

						INSERT INTO dbo.TelebetCommSet
						(
							CompNo,
							YearMth,
							CapitalType,
							CurrCode,
							AgentRatio,
							ShareRatio,
							CommRate,
							ConsumeRate,
							EffectDt,
							ExpireDt,
							UpdBy,
							UpdDt
						)
						SELECT
								CompNo,
								YearMth,
								CapitalType,
								CurrCode,
								AgentRatio,
								ShareRatio,
								CommRate,
								ConsumeRate,
								@sUpdDt,
								NULL,
								UpdBy,
								@sUpdDt
						FROM
							#sDataSet_SetTelebetCommSet
						WHERE 
							wRowNum = @sLoopStart

					END
					ELSE IF (SELECT RecordState FROM #sDataSet_SetTelebetCommSet where wRowNum = @sLoopStart) = 'U' BEGIN

						-- Insert new record and Update wExpireDate to now

						--EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT 		        
				
						INSERT INTO dbo.TelebetCommSet
						(
							CompNo,
							YearMth,
							CapitalType,
							CurrCode,
							AgentRatio,
							ShareRatio,
							CommRate,
							ConsumeRate,
							EffectDt,
							ExpireDt,
							UpdBy,
							UpdDt
						)
						SELECT
								CompNo,
								YearMth,
								CapitalType,
								CurrCode,
								AgentRatio,
								ShareRatio,
								CommRate,
								ConsumeRate,
								@sUpdDt,
								NULL,
								UpdBy,
								@sUpdDt
						FROM
							#sDataSet_SetTelebetCommSet
						WHERE 
							wRowNum = @sLoopStart


						UPDATE 
							ct
						SET
							ExpireDt = @sUpdDt,UpdBy = tmp.UpdBy, UpdDt = @sUpdDt						
						FROM
	            			[dbo].[TelebetCommSet] ct 
						INNER JOIN
	            			#sDataSet_SetTelebetCommSet tmp ON tmp.wRowNum = @sLoopStart AND ct.RowID = tmp.RowID


					END
					ELSE IF (SELECT RecordState FROM #sDataSet_SetTelebetCommSet where wRowNum = @sLoopStart) = 'D' BEGIN

						--Delete mean update wExpireDate to now

						UPDATE 
							ct
						SET
							ExpireDt = @sUpdDt,UpdBy = tmp.UpdBy, UpdDt = @sUpdDt						
						FROM
	            			[dbo].[TelebetCommSet] ct 
						INNER JOIN
	            			#sDataSet_SetTelebetCommSet tmp ON tmp.wRowNum = @sLoopStart AND ct.RowID = tmp.RowID

					END

					Set @sLoopStart = @sLoopStart + 1
	
				END


			-- Return RowID affected
			SELECT
	        	RowID = RowID
	        FROM
	        	#sDataSet_SetTelebetCommSet
	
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
	          EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
       END CATCH
	
	    EXEC sp_xml_removedocument @sDocHandle
	END
GO

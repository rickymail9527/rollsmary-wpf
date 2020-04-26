SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetBPlaySet]
(
		/*
			- Get From GetBPlayComm
				wIsDiffRate - B數佣金設定 (股東佣差)
				IF SecretPlay, then wIsDiffRate = 'N'
				IF Not SecretPlay, then Get mBPlaySet - wIsDiffRate
			- IF wIsDiffRate = 'Y', Then create 股東佣差 record at eBPlaySettleItemSet
				(need 會計 to input and confirm)
			- When Bplay Settle, will compare the commissin diff between agent and 上線 (eBPlaySettleItemSet)	
			2020-01-03 OP#35022,加wYearMth字段，按週期設定
		*/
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
	        @sThisTableName			VARCHAR(50) = 'mBPlaySet', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRowID					BIGINT = 0,
	        @sDocHandle				INT,
			@sLoopStart				INT = 1,
			@sUpdDt					DATETIME2 = dbo.fnUTC8Now()
	        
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
	    	#sDataSet_SetBPlaySet
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID bigint,wCompNo int,wYearMth varchar(6),wCapitalType varchar(15),wCustType char(1),wAgentRatio numeric(18, 4),
	        wShareRatio numeric(18, 4),wCommRate numeric(18, 4),wEffectDate datetime2(7),wExpireDate datetime2(7),wUpdBy bigint,
	        wUpdDt datetime2(7),wForeignType char(1),wForeignCommRate numeric(18, 4),wPlayType varchar(10),wChipCode varchar(10),
	        wCurrCode varchar(3),wConsumeRate numeric(18, 4), wIsDiffRate CHAR(1), RecordState VARCHAR(1)
	    )
			    
	    BEGIN TRY
	
	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END
				        
				SET @sLoopStart = 1
				WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #sDataSet_SetBPlaySet))
				BEGIN

					IF (SELECT RecordState FROM #sDataSet_SetBPlaySet WHERE wRowNum = @sLoopStart) = 'I' BEGIN


						--EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT					
				
						INSERT INTO 
							[dbo].[mBPlaySet](wCompNo,wYearMth,wCapitalType,wCustType,wAgentRatio,
								wShareRatio,wCommRate,wEffectDate,wExpireDate,wUpdBy,
								wUpdDt,wForeignType,wForeignCommRate,wPlayType,wChipCode,
								wCurrCode,wConsumeRate,wIsDiffRate)
						SELECT
								wCompNo,wYearMth,wCapitalType,wCustType,wAgentRatio,
								wShareRatio,wCommRate,@sUpdDt,null,wUpdBy,
								@sUpdDt,wForeignType,wForeignCommRate,wPlayType,wChipCode,
								wCurrCode,wConsumeRate,wIsDiffRate
						FROM
							#sDataSet_SetBPlaySet 
						WHERE 
							wRowNum = @sLoopStart

					END
					ELSE IF (SELECT RecordState FROM #sDataSet_SetBPlaySet where wRowNum = @sLoopStart) = 'U' BEGIN

						-- Insert new record and Update wExpireDate to now

						--EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT 		        
				
						INSERT INTO 
							[dbo].[mBPlaySet](wCompNo,wYearMth,wCapitalType,wCustType,wAgentRatio,
								wShareRatio,wCommRate,wEffectDate,wExpireDate,wUpdBy,
								wUpdDt,wForeignType,wForeignCommRate,wPlayType,wChipCode,
								wCurrCode,wConsumeRate,wIsDiffRate)
						SELECT
								wCompNo,wYearMth,wCapitalType,wCustType,wAgentRatio,
								wShareRatio,wCommRate,@sUpdDt,null,wUpdBy,
								@sUpdDt,wForeignType,wForeignCommRate,wPlayType,wChipCode,
								wCurrCode,wConsumeRate,wIsDiffRate
						FROM
							#sDataSet_SetBPlaySet 
						WHERE 
							wRowNum = @sLoopStart


						UPDATE 
							ct
						SET
							wExpireDate = @sUpdDt,wUpdBy = tmp.wUpdBy, wUpdDt = @sUpdDt						
						FROM
	            			[dbo].[mBPlaySet] ct 
						INNER JOIN
	            			#sDataSet_SetBPlaySet tmp ON tmp.wRowNum = @sLoopStart AND ct.RowID = tmp.RowID


					END
					ELSE IF (SELECT RecordState FROM #sDataSet_SetBPlaySet where wRowNum = @sLoopStart) = 'D' BEGIN

						--Delete mean update wExpireDate to now

						UPDATE 
							ct
						SET
							wExpireDate = @sUpdDt,wUpdBy = tmp.wUpdBy, wUpdDt = @sUpdDt						
						FROM
	            			[dbo].[mBPlaySet] ct 
						INNER JOIN
	            			#sDataSet_SetBPlaySet tmp ON tmp.wRowNum = @sLoopStart AND ct.RowID = tmp.RowID

					END

					Set @sLoopStart = @sLoopStart + 1
	
				END


			-- Return RowID affected
			SELECT
	        	RowID = RowID
	        FROM
	        	#sDataSet_SetBPlaySet
	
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

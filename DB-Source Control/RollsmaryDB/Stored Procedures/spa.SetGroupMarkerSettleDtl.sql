SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	 CREATE PROCEDURE [spa].[SetGroupMarkerSettleDtl]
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
	        @sThisTableName			VARCHAR(50) = 'eGroupMarkerSettleDtl', -- For RowID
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
	    	#sDataSet_SetGroupMarkerSettleDtl
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID BIGINT,
			wRefRID BIGINT,
			wCompNo INT,
			wCageCodeIn BIGINT,
			wCurrCode VARCHAR(3),
			wRolling NUMERIC(18, 4),
			wWinLoss NUMERIC(18, 4),
			wTips NUMERIC(18, 4),
			wSettleAmount NUMERIC(18, 4),
			wCompSettleAmt NUMERIC(18, 4),
			wGrpSettleAmt NUMERIC(18, 4),
			wExtGrpProfitRate NUMERIC(12, 6),
			RecordState VARCHAR(1)
	    )
			    
	    BEGIN TRY
	
	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END
				        
				SET @sLoopStart = 1
				WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #sDataSet_SetGroupMarkerSettleDtl))
				BEGIN

					IF (SELECT RecordState FROM #sDataSet_SetGroupMarkerSettleDtl WHERE wRowNum = @sLoopStart) = 'I' BEGIN


						EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT					
				
						UPDATE ds SET                        
							ds.RowID = @sRowID
						FROM
							#sDataSet_SetGroupMarkerSettleDtl ds
						WHERE 
							wRowNum = @sLoopStart

						INSERT INTO 
							[dbo].[eGroupMarkerSettleDtl](RowID,wRefRID,wCompNo,wCageCodeIn,wCurrCode,wRolling
								,wWinLoss,wTips,wSettleAmount,wCompSettleAmt,wGrpSettleAmt,wExtGrpProfitRate)
						SELECT
								RowID,wRefRID,wCompNo,wCageCodeIn,wCurrCode,wRolling
								,wWinLoss,wTips,wSettleAmount,wCompSettleAmt,wGrpSettleAmt,wExtGrpProfitRate
						FROM
							#sDataSet_SetGroupMarkerSettleDtl 
						WHERE 
							wRowNum = @sLoopStart

					END

					Set @sLoopStart = @sLoopStart + 1
	
				END


			-- Return RowID affected
			SELECT
	        	RowID = RowID
	        FROM
	        	#sDataSet_SetGroupMarkerSettleDtl
	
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

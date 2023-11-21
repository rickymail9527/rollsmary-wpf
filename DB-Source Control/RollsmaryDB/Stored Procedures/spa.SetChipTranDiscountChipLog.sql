SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

Create PROCEDURE [spa].[SetChipTranDiscountChipLog]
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
	        @sThisTableName			VARCHAR(50) = 'eChipTranDiscountChipLog', -- For RowID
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
				#sDataSet_SetChipTranDiscountChipLog
			FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
			WITH (
				RowID BIGINT ,
				wCompNo INT ,
				wCageCodeIn VARCHAR(14) ,
				wDate DATE ,
				wCurDateTime DATETIME2(7) ,
				wAgentCodeIn VARCHAR(14) ,
				wDepositor NVARCHAR(50) ,
				wGuid VARCHAR(30) ,
				wTranType VARCHAR(5) ,
				wCurrCode VARCHAR(3) ,
				wAmount NUMERIC(18, 4) ,
				wDiffAmount NUMERIC(18, 4) ,
				wDiscountAmount NUMERIC(18, 4) ,
				wSourceType VARCHAR(15) ,
				wStatus CHAR(1) ,
				wRemark NVARCHAR(200) ,
				wCurrCode_Org VARCHAR(3) ,
				wFxRate NUMERIC(12, 6) ,
				wCompNo_Org INT ,
				wCageCodeIn_Org VARCHAR(14) ,
				wAgentCodeIn_Org VARCHAR(14) ,
				wAmount_Org NUMERIC(18, 4) ,
				wUpdBy BIGINT ,
				RecordStage VARCHAR(1)
			)
					    

	
	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END
				        
				SET @sLoopStart = 1
				WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #sDataSet_SetChipTranDiscountChipLog))
				BEGIN

					IF (SELECT RecordStage FROM #sDataSet_SetChipTranDiscountChipLog WHERE wRowNum = @sLoopStart) = 'I' BEGIN
					
						EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT					
						
						INSERT INTO [dbo].[eChipTranDiscountChipLog](
							RowID
							,wCompNo
							,wCageCodeIn
							,wDate
							,wCurDateTime
							,wAgentCodeIn
							,wDepositor
							,wGuid
							,wTranType
							,wCurrCode
							,wAmount
							,wDiffAmount
							,wDiscountAmount
							,wSourceType
							,wStatus
							,wRemark
							,wCurrCode_Org
							,wFxRate
							,wCompNo_Org
							,wCageCodeIn_Org
							,wAgentCodeIn_Org
							,wAmount_Org
							,wUpdBy
							)
						SELECT
							@sRowID
							,wCompNo
							,wCageCodeIn
							,wDate
							,wCurDateTime
							,wAgentCodeIn
							,wDepositor
							,wGuid
							,wTranType
							,wCurrCode
							,wAmount
							,wDiffAmount
							,wDiscountAmount
							,wSourceType
							,wStatus
							,wRemark
							,wCurrCode_Org
							,wFxRate
							,wCompNo_Org
							,wCageCodeIn_Org
							,wAgentCodeIn_Org
							,wAmount_Org
							,wUpdBy
						FROM
							#sDataSet_SetChipTranDiscountChipLog dss
						WHERE 
							wRowNum = @sLoopStart

					END
					ELSE IF (SELECT RecordStage FROM #sDataSet_SetChipTranDiscountChipLog where wRowNum = @sLoopStart) = 'U' BEGIN

						UPDATE ercd
						SET wCompNo = tmp.wCompNo,
							wCageCodeIn = tmp.wCageCodeIn,
							wDate = tmp.wDate,
							wCurDateTime = tmp.wCurDateTime,
							wAgentCodeIn = tmp.wAgentCodeIn,
							wDepositor = tmp.wDepositor,
							wGuid = tmp.wGuid,
							wTranType = tmp.wTranType,
							wCurrCode = tmp.wCurrCode,
							wAmount = tmp.wAmount,
							wDiffAmount = tmp.wDiffAmount,
							wDiscountAmount = tmp.wDiscountAmount,
							wSourceType = tmp.wSourceType,
							wStatus = tmp.wStatus,
							wRemark = tmp.wRemark,
							wCurrCode_Org = tmp.wCurrCode_Org,
							wFxRate = tmp.wFxRate,
							wCompNo_Org = tmp.wCompNo_Org,
							wCageCodeIn_Org = tmp.wCageCodeIn_Org,
							wAgentCodeIn_Org = tmp.wAgentCodeIn_Org,
							wAmount_Org = tmp.wAmount_Org,
							wUpdBy = tmp.wUpdBy
						FROM [dbo].[eChipTranDiscountChipLog] ercd INNER JOIN #sDataSet_SetChipTranDiscountChipLog tmp ON tmp.wRowNum = @sLoopStart AND ercd.RowID = tmp.RowID;
					END

					Set @sLoopStart = @sLoopStart + 1
	
				END

			-- Return RowID affected
			IF (@pRtnTable = 'Y')
			BEGIN
				SELECT
	        		RowID = RowID
				FROM
	        		#sDataSet_SetChipTranDiscountChipLog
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

		IF OBJECT_ID('tempdb..#sDataSet_SetChipTranDiscountChipLog') IS NOT NULL 
			DROP TABLE #sDataSet_SetChipTranDiscountChipLog
	END




GO

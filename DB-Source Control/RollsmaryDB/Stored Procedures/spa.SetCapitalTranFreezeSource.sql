SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

	 CREATE PROCEDURE [spa].[SetCapitalTranFreezeSource]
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
	        @sThisTableName			VARCHAR(50) = 'eCapitalTranFreezeSource', -- For RowID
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
				#sDataSet_SetCapitalTranFreezeSource
			FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
			WITH (
				RowID BIGINT, 
				wCompNo int,
				wCageCodeIn varchar(14),
				wCurDateTime datetime2(7),
				wBatchGuid varchar(30),
				wGuid varchar(30),
				wRefRid bigint,
				wRefNo varchar(50),
				wType varchar(20),
				wTranType varchar(5),
				wCurrCode varchar(3),
				wAmount numeric(18,4),
				wTotSetAmt numeric(18,4),
				wSourceType varchar(15),
				wStatus char(1),
				wRemark nvarchar(200),
				wCurrCode_Org varchar(3),
				wFxRate numeric(12,6),
				wCompNo_Org int,
				wCageCodeIn_Org varchar(14),
				wAgentCodeIn_Org varchar(14),
				wAmount_Org numeric(18,4),
				wSettleRid bigint,
				wTotSetAmt_Org numeric(18,4),
				wRollingXML NVARCHAR(4000),
				wTransferXML NVARCHAR(4000),
				RecordStage VARCHAR(1)
			)
					    

	
	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END
				        
				SET @sLoopStart = 1
				WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #sDataSet_SetCapitalTranFreezeSource))
				BEGIN

					IF (SELECT RecordStage FROM #sDataSet_SetCapitalTranFreezeSource WHERE wRowNum = @sLoopStart) = 'I' BEGIN
					
						EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT					
						
						INSERT INTO [dbo].[eCapitalTranFreezeSource](
							RowID, 
							wCompNo,
							wCageCodeIn,
							wCurDateTime,
							wBatchGuid,
							wGuid,
							wRefRid,
							wRefNo,
							wType,
							wTranType,
							wCurrCode,
							wAmount,
							wTotSetAmt,
							wSourceType,
							wStatus,
							wRemark,
							wCurrCode_Org,
							wFxRate,
							wCompNo_Org,
							wCageCodeIn_Org,
							wAgentCodeIn_Org,
							wAmount_Org,
							wSettleRid,
							wTotSetAmt_Org,
							wRollingXML,
							wTransferXML
							)
						SELECT
							@sRowID,
							wCompNo,
							wCageCodeIn,
							wCurDateTime,
							wBatchGuid,
							wGuid,
							wRefRid,
							wRefNo,
							wType,
							wTranType,
							wCurrCode,
							wAmount,
							wTotSetAmt,
							wSourceType,
							wStatus,
							wRemark,
							wCurrCode_Org,
							wFxRate,
							wCompNo_Org,
							wCageCodeIn_Org,
							wAgentCodeIn_Org,
							wAmount_Org,
							wSettleRid,
							wTotSetAmt_Org,
							wRollingXML,
							wTransferXML
						FROM
							#sDataSet_SetCapitalTranFreezeSource dss
						WHERE 
							wRowNum = @sLoopStart

					END
					ELSE IF (SELECT RecordStage FROM #sDataSet_SetCapitalTranFreezeSource where wRowNum = @sLoopStart) = 'U' BEGIN

						UPDATE 
							ercd
						SET
							wCompNo = tmp.wCompNo,
							wCageCodeIn = tmp.wCageCodeIn,
							wCurDateTime = tmp.wCurDateTime,
							wBatchGuid = tmp.wBatchGuid,
							wGuid = tmp.wGuid,
							wRefRid = tmp.wRefRid,
							wRefNo = tmp.wRefNo,
							wType = tmp.wType,
							wTranType = tmp.wTranType,
							wCurrCode = tmp.wCurrCode,
							wAmount = tmp.wAmount,
							wTotSetAmt = tmp.wTotSetAmt,
							wSourceType = tmp.wSourceType,
							wStatus = tmp.wStatus,
							wRemark = tmp.wRemark,
							wCurrCode_Org = tmp.wCurrCode_Org,
							wFxRate = tmp.wFxRate,
							wCompNo_Org = tmp.wCompNo_Org,
							wCageCodeIn_Org = tmp.wCageCodeIn_Org,
							wAgentCodeIn_Org = tmp.wAgentCodeIn_Org,
							wAmount_Org = tmp.wAmount_Org,
							wSettleRid = tmp.wSettleRid,
							wTotSetAmt_Org = tmp.wTotSetAmt_Org,
							wRollingXML = tmp.wRollingXML,
							wTransferXML = tmp.wTransferXML
						FROM
	            			[dbo].[eCapitalTranFreezeSource] ercd 
						INNER JOIN
	            			#sDataSet_SetCapitalTranFreezeSource tmp ON tmp.wRowNum = @sLoopStart AND ercd.RowID = tmp.RowID


					END
					--ELSE IF (SELECT RecordState FROM #sDataSet_SetCapitalTranFreezeSource where wRowNum = @sLoopStart) = 'D' BEGIN

					--	--Delete mean update wExpireDate to now

					--	DELETE eami
					--	FROM 							
	    --        			[dbo].[eCapitalTranFreezeSource] eami 
					--	INNER JOIN
	    --        			#sDataSet_SetCapitalTranFreezeSource tmp ON tmp.wRowNum = @sLoopStart AND eami.RowID = tmp.RowID

					--END

					Set @sLoopStart = @sLoopStart + 1
	
				END


			-- Return RowID affected
			IF (@pRtnTable = 'Y')
			BEGIN
				SELECT
	        		RowID = RowID
				FROM
	        		#sDataSet_SetCapitalTranFreezeSource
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

		IF OBJECT_ID('tempdb..#sDataSet_SetCapitalTranFreezeSource') IS NOT NULL 
			DROP TABLE #sDataSet_SetCapitalTranFreezeSource
	END





GO

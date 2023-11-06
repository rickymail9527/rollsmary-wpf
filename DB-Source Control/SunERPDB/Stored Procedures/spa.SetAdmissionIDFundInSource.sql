SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetAdmissionIDFundInSource]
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
        @sThisTableName			VARCHAR(50) = 'AdmissionIDFundInSource', -- For RowID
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
		SELECT
			wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
			*
		INTO
			#sDataSet_SetAdmissionIDFundInSource
		FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID BIGINT, 
			CompNo int,
			CageCodeIn varchar(14),
			CrtTimestamp datetime2(7),
			AgentCodeIn VARCHAR(14),
			AdmissionID BIGINT,
			UUID varchar(30),
			RecType varchar(20),
			TranType varchar(5),
			CurrCode varchar(3),
			Amount numeric(18,4),
			TotSetAmt numeric(18,4),
			ActualAmount numeric(18,4),
			ActualTotSetAmt numeric(18,4),
			SourceType varchar(15),
			RecStatus char(1),
			Remark nvarchar(200),
			CurrCode_Org varchar(3),
			FxRate numeric(12,6),
			CompNo_Org int,
			CageCodeIn_Org varchar(14),
			AgentCodeIn_Org varchar(14),
			Amount_Org numeric(18,4),
			ActualAmount_Org numeric(18,4),
			RecordStage VARCHAR(1)
		)

        IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END
			        
			SET @sLoopStart = 1
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #sDataSet_SetAdmissionIDFundInSource))
			BEGIN

				IF (SELECT RecordStage FROM #sDataSet_SetAdmissionIDFundInSource WHERE wRowNum = @sLoopStart) = 'I' BEGIN
				
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT					
					
					INSERT INTO [dbo].[AdmissionIDFundInSource](
						RowID, 
						CompNo,
						CageCodeIn,
						CrtTimestamp,
						AgentCodeIn,
						AdmissionID,
						UUID,
						RecType,
						TranType,
						CurrCode,
						Amount,
						TotSetAmt,
						ActualAmount,
						ActualTotSetAmt,
						SourceType,
						RecStatus,
						Remark,
						CurrCode_Org,
						FxRate,
						CompNo_Org,
						CageCodeIn_Org,
						AgentCodeIn_Org,
						Amount_Org,
						ActualAmount_Org
						)
					SELECT
						@sRowID,
						CompNo,
						CageCodeIn,
						CrtTimestamp,
						AgentCodeIn,
						AdmissionID,
						UUID,
						RecType,
						TranType,
						CurrCode,
						Amount,
						TotSetAmt,
						ActualAmount,
						ActualTotSetAmt,
						SourceType,
						RecStatus,
						Remark,
						CurrCode_Org,
						FxRate,
						CompNo_Org,
						CageCodeIn_Org,
						AgentCodeIn_Org,
						Amount_Org,
						ActualAmount_Org
					FROM
						#sDataSet_SetAdmissionIDFundInSource dss
					WHERE 
						wRowNum = @sLoopStart

				END
				ELSE IF (SELECT RecordStage FROM #sDataSet_SetAdmissionIDFundInSource where wRowNum = @sLoopStart) = 'U' BEGIN

   					--2017-12-13 #41019, OP#14874 Bug 戶口電話區號更改, 如果没有wCountryCode的话，用top 1
					UPDATE 
						ercd
					SET
						CompNo = tmp.CompNo,
						CageCodeIn = tmp.CageCodeIn,
						CrtTimestamp = tmp.CrtTimestamp,
						AgentCodeIn = tmp.AgentCodeIn,
						AdmissionID = tmp.AdmissionID,
						UUID = tmp.UUID,
						RecType = tmp.RecType,
						TranType = tmp.TranType,
						CurrCode = tmp.CurrCode,
						Amount = tmp.Amount,
						TotSetAmt = tmp.TotSetAmt,
						ActualAmount = tmp.ActualAmount,
						ActualTotSetAmt = tmp.ActualTotSetAmt,
						SourceType = tmp.SourceType,
						RecStatus = tmp.RecStatus,
						Remark = tmp.Remark,
						CurrCode_Org = tmp.CurrCode_Org,
						FxRate = tmp.FxRate,
						CompNo_Org = tmp.CompNo_Org,
						CageCodeIn_Org = tmp.CageCodeIn_Org,
						AgentCodeIn_Org = tmp.AgentCodeIn_Org,
						Amount_Org = tmp.Amount_Org,
						ActualAmount_Org = tmp.ActualAmount_Org
					FROM
            			[dbo].[AdmissionIDFundInSource] ercd 
					INNER JOIN
            			#sDataSet_SetAdmissionIDFundInSource tmp ON tmp.wRowNum = @sLoopStart AND ercd.RowID = tmp.RowID


				END
				--ELSE IF (SELECT RecordState FROM #sDataSet_SetAdmissionIDFundInSource where wRowNum = @sLoopStart) = 'D' BEGIN

				--	--Delete mean update wExpireDate to now

				--	DELETE eami
				--	FROM 							
    --        			[dbo].[AdmissionIDFundInSource] eami 
				--	INNER JOIN
    --        			#sDataSet_SetAdmissionIDFundInSource tmp ON tmp.wRowNum = @sLoopStart AND eami.RowID = tmp.RowID

				--END

				Set @sLoopStart = @sLoopStart + 1

			END


		-- Return RowID affected
		IF (@pRtnTable = 'Y')
		BEGIN
			SELECT
        		RowID = RowID
			FROM
        		#sDataSet_SetAdmissionIDFundInSource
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

	IF OBJECT_ID('tempdb..#sDataSet_SetAdmissionIDFundInSource') IS NOT NULL 
		DROP TABLE #sDataSet_SetAdmissionIDFundInSource
END









GO

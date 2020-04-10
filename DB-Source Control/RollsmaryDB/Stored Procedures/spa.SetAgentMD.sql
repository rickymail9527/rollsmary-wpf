SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spa].[SetAgentMD]
	(
	/*
		版面 : 市場部 -> MD公司卡
	*/
	@pXML XML,
	@pMainCompNo INT,
	@pErrCode INT = 0 OUTPUT,
	@pErrMsg NVARCHAR(200) OUTPUT
	)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sThisTableName VARCHAR(50) = 'mAgentMD', -- For RowID
		@sBeginTranCount INT = 0,
		@sRecCount INT = 0,
		@sLoopStart INT = 1,
		@sRowID BIGINT = 0,
		@sDocHandle INT
	DECLARE @sReturnRowID TABLE (RowID BIGINT)

	--select * from @sReturnRowID
	SET @sBeginTranCount = @@trancount;

	SELECT @pErrCode = 0,
		@pErrMsg = '';

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT,
		@pXML

	SELECT wRowNum = ROW_NUMBER() OVER (
			ORDER BY RecordState
			),
		*
	INTO #sDataSet
	FROM OPENXML(@sDocHandle, 'DataSet/Record', 1) WITH (
			RowID BIGINT,
			wAgentCodeIn VARCHAR(14),
			wCurDateTime DATETIME2(7),
			wStatus CHAR(1),
      		wUpdBy BIGINT,
			wUpdDt DATETIME2(7),
			wType VARCHAR(20),
			RecordState VARCHAR(1)
			)

	BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking
		IF @sBeginTranCount = 0
		BEGIN
			BEGIN TRAN
		END

		SET @sLoopStart = 1

		WHILE (
				@sLoopStart <= (
					SELECT COUNT(*)
					FROM #sDataSet
					)
				)
		BEGIN
			IF (
					SELECT RecordState
					FROM #sDataSet
					WHERE wRowNum = @sLoopStart
					) = 'I'
			BEGIN
				-- validation---------------------------------------------------------
				IF (
						SELECT COUNT(1)
						FROM #sDataSet s
						INNER JOIN mAgentMD amd
							ON amd.wAgentCodeIn = s.wAgentCodeIn
								AND amd.wType = s.wType
								AND s.wRowNum = @sLoopStart
						) > 0
				BEGIN
					SET @pErrCode = 1
					SET @pErrMsg = N'紀錄重覆,請檢查'

					RAISERROR (
							@pErrMsg,
							16,
							1
							);
				END

				---------------------------------------------------------
				EXEC spa.GetRowId @pMainCompNo,
					@sThisTableName,
					@sRowID OUTPUT

				-- MAIN Logic here, example here is inserting dataset to mAgentMD
				INSERT INTO dbo.mAgentMD (
					RowID,
					wAgentCodeIn,
					wCurDateTime,
					wStatus,
					wUpdBy,
					wUpdDt,
					wType
					)
				SELECT @sRowID,
					wAgentCodeIn,
					wUpdDt,
					wStatus,
					wUpdBy,
					wUpdDt,
					wType
					
				FROM #sDataSet
				WHERE wRowNum = @sLoopStart
			END
			ELSE IF (
					SELECT RecordState
					FROM #sDataSet
					WHERE wRowNum = @sLoopStart
					) = 'U'
			BEGIN
				UPDATE amd
				SET
					wAgentCodeIn = tmp.wAgentCodeIn,
					wStatus = tmp.wStatus,
					wUpdBy = tmp.wUpdBy,
					wUpdDt = tmp.wUpdDt,
					wType = tmp.wType
				FROM mAgentMD amd
				INNER JOIN #sDataSet tmp
					ON amd.RowID = tmp.RowID
						AND wRowNum = @sLoopStart
			END

			SET @sLoopStart = @sLoopStart + 1
		END

		IF @sBeginTranCount = 0
			AND @@trancount > 0
		BEGIN
			COMMIT
		END
	END TRY

	BEGIN CATCH
		DECLARE @sErrorNum INT,
			@sCatchErrorMessage NVARCHAR(4000),
			@xstate INT,
			@sProcedureName VARCHAR(100),
			@sRtnCodeLog INT,
			@sErrMessageLog NVARCHAR(4000)

		SELECT @sErrorNum = ERROR_NUMBER(),
			@sCatchErrorMessage = ERROR_MESSAGE(),
			@xstate = XACT_STATE(),
			@sProcedureName = OBJECT_NAME(@@PROCID)

		IF ISNULL(@pErrCode, 0) = 0
		BEGIN
			SET @pErrCode = 999;
		END

		SET @pErrMsg = CONCAT (
				@pErrMsg,
				CHAR(10),
				'(',
				@sErrorNum,
				') ',
				@sCatchErrorMessage
				);

		IF @sBeginTranCount = 0
			AND (
				@xstate = 1
				OR @xstate = - 1
				)
		BEGIN
			-- transaction created within this sp
			ROLLBACK;
		END

		-- Write Log
		EXEC spa.WriteErrorLog @pMainCompNo,
			@pMainCompNo,
			@sProcedureName,
			@pErrMsg,
			@sRtnCodeLog OUTPUT,
			@sErrMessageLog OUTPUT
	END CATCH

	EXEC sp_xml_removedocument @sDocHandle
END


GO

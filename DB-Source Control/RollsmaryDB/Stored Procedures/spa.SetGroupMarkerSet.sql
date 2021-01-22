SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetGroupMarkerSet] (
	/*
			版面 : 戶口 -> 外團佔成設定
		*/
	@pXML XML,
	@pMainCompNo INT,
	@pNonceToken VARCHAR(64),
	@pErrCode INT = 0 OUTPUT,
	@pErrMsg NVARCHAR(200) OUTPUT
	)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sThisTableName VARCHAR(50) = 'mGroupMarkerSet', -- For RowID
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
			wCurDateTime DATETIME2(7),
			wAgentCodeIn VARCHAR(14),
			wCompNo INT,
			wCageCodeIn VARCHAR(14),
			wCurrCode VARCHAR(3),
			wProfitRate NUMERIC(12, 6),
			wStatus CHAR(1),
			wUpdby BIGINT,
			wUpdDt DATETIME2(7),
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
						INNER JOIN mGroupMarkerSet mgms
							ON mgms.wCageCodeIn = s.wCageCodeIn
								AND mgms.wCompNo = s.wCompNo
								AND mgms.wAgentCodeIn = s.wAgentCodeIn
								AND mgms.wCurrCode = s.wCurrCode
								AND mgms.wStatus <> 'T'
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

				-- MAIN Logic here, example here is inserting dataset to mGroupMarkerSet
				INSERT INTO mGroupMarkerSet (
					RowID,
					wCurDateTime,
					wAgentCodeIn,
					wCompNo,
					wCageCodeIn,
					wCurrCode,
					wProfitRate,
					wStatus,
					wUpdby,
					wUpdDt
					)
				SELECT @sRowID,
					wCurDateTime,
					wAgentCodeIn,
					wCompNo,
					wCageCodeIn,
					wCurrCode,
					wProfitRate,
					wStatus,
					wUpdby,
					wUpdDt
				FROM #sDataSet
				WHERE wRowNum = @sLoopStart
			END
			ELSE IF (
					SELECT RecordState
					FROM #sDataSet
					WHERE wRowNum = @sLoopStart
					) = 'U'
			BEGIN
				UPDATE mgms
				SET
					--RowID	=	tmp.RowID,
					--wCurDateTime	=	tmp.wCurDateTime,
					--wAgentCodeIn	=	tmp.wAgentCodeIn,
					--wCompNo	=	tmp.wCompNo,
					--wCageCodeIn	=	tmp.wCageCodeIn,
					--wCurrCode	=	tmp.wCurrCode,
					--wProfitRate	=	tmp.wProfitRate,
					wStatus = 'T',
					wUpdby = tmp.wUpdby,
					wUpdDt = tmp.wUpdDt
				FROM mGroupMarkerSet mgms
				INNER JOIN #sDataSet tmp
					ON mgms.RowID = tmp.RowID
						AND wRowNum = @sLoopStart

				-- validation---------------------------------------------------------
				IF (
						SELECT COUNT(1)
						FROM #sDataSet s
						INNER JOIN mGroupMarkerSet mgms
							ON mgms.wCageCodeIn = s.wCageCodeIn
								AND mgms.wCompNo = s.wCompNo
								AND mgms.wAgentCodeIn = s.wAgentCodeIn
								AND mgms.wCurrCode = s.wCurrCode
								AND mgms.wStatus <> 'T'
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

	
				INSERT INTO mGroupMarkerSet (
					RowID,
					wCurDateTime,
					wAgentCodeIn,
					wCompNo,
					wCageCodeIn,
					wCurrCode,
					wProfitRate,
					wStatus,
					wUpdby,
					wUpdDt
					)
				SELECT @sRowID,
					wCurDateTime,
					wAgentCodeIn,
					wCompNo,
					wCageCodeIn,
					wCurrCode,
					wProfitRate,
					wStatus,
					wUpdby,
					wUpdDt
				FROM #sDataSet
				WHERE wRowNum = @sLoopStart
			END
			ELSE IF (
					SELECT RecordState
					FROM #sDataSet
					WHERE wRowNum = @sLoopStart
					) = 'D'
			BEGIN
				--DELETE FROM mGroupMarkerSet WHERE RowID IN (SELECT RowID FROM #sDataSet)
				UPDATE mgms
				SET wStatus = 'T',
					wUpdby = tmp.wUpdby,
					wUpdDt = tmp.wUpdDt
				FROM mGroupMarkerSet mgms
				INNER JOIN #sDataSet tmp
					ON mgms.RowID = tmp.RowID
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

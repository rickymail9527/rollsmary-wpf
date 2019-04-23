
/**** eCustExternalRollDtl ****/
CREATE PROCEDURE [spa].[SetTelebetTranDtl] (
	@pXML XML,
	@pActionType CHAR(1), -- I/U/D
	@pMainCompNo INT,
	@pNonceToken VARCHAR(64),
	@pErrCode INT = 0 OUTPUT,
	@pErrMsg NVARCHAR(200) OUTPUT,
	@pReturnRID BIGINT OUTPUT
	)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sThisTableName VARCHAR(50) = 'eTelebetTranDtl', -- For RowID
		@sBeginTranCount INT = 0,
		@sRecCount INT = 0,
		@sRuningIndex INT = 1,
		@sRowID BIGINT = 0,
		@sDocHandle INT
	DECLARE @sReturnRowID TABLE (RowID BIGINT)

	SET @sBeginTranCount = @@trancount;

	SELECT @pErrCode = 0,
		@pErrMsg = '';

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML

	--  eCustExternalRollDtl
	SELECT wRowNum = ROW_NUMBER() OVER (
			ORDER BY RowID
			),
		*
	INTO #sDataSet_TelebetTranDtl
	FROM OPENXML(@sDocHandle, 'DataSet/Record', 1) WITH (
			RowID BIGINT,
			wTelebetTranRid BIGINT,
			wCurDateTime DATETIME2(7),
			wType VARCHAR(20),
			wAmount NUMERIC(18,4),
			wSysStatus CHAR(1),
			wResponseStatus CHAR(1),
			wHoldRefNo VARCHAR(15),
			wBPlayRefNo varchar(15),
			wUpdBy BIGINT,
			wUpdDt datetime2(7)
			)

	-- better don't put everything within try, for example
	-- getting mSysTable value
	-- getting currency, period, mCompany ...
	BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking
		IF @sBeginTranCount = 0
		BEGIN
			BEGIN TRAN
		END

		IF @pActionType = 'I'
		BEGIN
			-- Set RowID by Sequence
			UPDATE #sDataSet_TelebetTranDtl
			SET RowID = 0;

			SELECT @sRecCount = COUNT(*)
			FROM #sDataSet_TelebetTranDtl

			WHILE @sRuningIndex <= @sRecCount
			BEGIN
				EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT

				UPDATE #sDataSet_TelebetTranDtl
				SET RowID = @sRowID
				WHERE wRowNum = @sRuningIndex

				SET @sRuningIndex = @sRuningIndex + 1;
			END

			INSERT INTO [dbo].[eTelebetTranDtl] (
				[RowID],
				[wTelebetTranRid],
				[wCurDateTime],
				[wType],
				[wAmount],
				[wSysStatus],
				[wResponseStatus],
				[wHoldRefNo],
				[wBPlayRefNo],
				[wUpdBy],
				[wUpdDt]
				)
			SELECT [RowID],
				[wTelebetTranRid],
				[wCurDateTime],
				[wType],
				[wAmount],
				[wSysStatus],
				[wResponseStatus],
				[wHoldRefNo],
				[wBPlayRefNo],
				[wUpdBy],
				dbo.fnUTC8Now()
			FROM #sDataSet_TelebetTranDtl
		END
		ELSE IF @pActionType = 'U'
		BEGIN
			UPDATE ttd
			SET wTelebetTranRid = ISNULL(tmp.wTelebetTranRid, ttd.wTelebetTranRid),
				wCurDateTime = ISNULL(tmp.wCurDateTime, ttd.wCurDateTime),
				wType = ISNULL(tmp.wType, ttd.wType),
				wAmount = ISNULL(tmp.wAmount, ttd.wAmount),
				wSysStatus = ISNULL(tmp.wSysStatus, ttd.wSysStatus),
				wResponseStatus = ISNULL(tmp.wResponseStatus, ttd.wResponseStatus),
				wHoldRefNo = ISNULL(tmp.wHoldRefNo, ttd.wHoldRefNo),
				wBPlayRefNo = ISNULL(tmp.wBPlayRefNo, ttd.wBPlayRefNo),
				wUpdBy = ISNULL(tmp.wUpdBy, ttd.wUpdBy),
				wUpdDt = dbo.fnUTC8Now()
			FROM [dbo].[eTelebetTranDtl] [ttd]
			INNER JOIN #sDataSet_TelebetTranDtl tmp
				ON ttd.RowID = tmp.RowID
		END
		ELSE IF @pActionType = 'D'
		BEGIN
			DELETE [dbo].[eTelebetTranDtl]
			WHERE RowID IN (
					SELECT RowID
					FROM #sDataSet_TelebetTranDtl
					);
		END

		-- Return RowID affected
		SELECT TOP 1 @pReturnRID = RowID
		FROM #sDataSet_TelebetTranDtl;

		SELECT RowID = RowID
		FROM #sDataSet_TelebetTranDtl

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
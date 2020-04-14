SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

/**** mCustExternal ****/
CREATE PROCEDURE [spa].[SetCustExternalRoll] (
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

	DECLARE @sThisTableName VARCHAR(50) = 'eCustExternalRoll', -- For RowID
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

	--  eCustExternalRoll
	SELECT wRowNum = ROW_NUMBER() OVER (
			ORDER BY RowID
			),
		*
	INTO #sDataSet
	FROM OPENXML(@sDocHandle, 'DataSet/Record', 1) WITH (
			RowID BIGINT,
			wCompNo INT,
			wDate DATE,
			wShift CHAR(1),
			wCurDateTime DATETIME2(7),
			wAgentCodeIn VARCHAR(14),
			wCustomerRid BIGINT,
			wRollTranRid BIGINT,
			wCurrCode VARCHAR(3),
			wTotRollingAmt NUMERIC(18,4),
			wTotWinLoss NUMERIC(18,4),
			wStatus CHAR(1),
			wSysStage CHAR(1),
			wUpdBy BIGINT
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
			UPDATE #sDataSet
			SET RowID = 0;

			SELECT @sRecCount = COUNT(*)
			FROM #sDataSet

			WHILE @sRuningIndex <= @sRecCount
			BEGIN
				EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT

				UPDATE #sDataSet
				SET RowID = @sRowID
				WHERE wRowNum = @sRuningIndex

				SET @sRuningIndex = @sRuningIndex + 1;
			END

			INSERT INTO [dbo].[eCustExternalRoll] (
				[RowID],
				[wCompNo],
				[wDate],
				[wShift],
				[wCurDateTime],
				[wAgentCodeIn],
				[wCustomerRid],
				[wRollTranRid],
				[wCurrCode],
				[wTotRollingAmt],
				[wTotWinLoss],
				[wStatus],
				[wSysStage],
				[wUpdBy],
				[wUpdDt]
				)
			SELECT [RowID],
				[wCompNo],
				[wDate],
				[wShift],
				[wCurDateTime],
				[wAgentCodeIn],
				[wCustomerRid],
				[wRollTranRid],
				[wCurrCode],
				[wTotRollingAmt],
				[wTotWinLoss],
				[wStatus],
				[wSysStage],
				[wUpdBy],
				dbo.fnUTC8Now()
			FROM #sDataSet
		END
		ELSE IF @pActionType = 'U'
		BEGIN
			UPDATE mce
			SET RowID = ISNULL(tmp.RowID, mce.RowID),
				wCompNo = ISNULL(tmp.wCompNo, mce.wCompNo),
				wDate = ISNULL(tmp.wDate, mce.wDate),
				wShift = ISNULL(tmp.wShift, mce.wShift),
				wCurDateTime = ISNULL(tmp.wCurDateTime, mce.wCurDateTime),
				wAgentCodeIn = ISNULL(tmp.wAgentCodeIn, mce.wAgentCodeIn),
				wCustomerRid = ISNULL(tmp.wCustomerRid, mce.wCustomerRid),
				wRollTranRid = ISNULL(tmp.wRollTranRid, mce.wRollTranRid),
				wCurrCode = ISNULL(tmp.wCurrCode, mce.wCurrCode),
				wTotRollingAmt = ISNULL(tmp.wTotRollingAmt, mce.wTotRollingAmt),
				wTotWinLoss = ISNULL(tmp.wTotWinLoss, mce.wTotWinLoss),
				wStatus = ISNULL(tmp.wStatus, mce.wStatus),
				wSysStage = ISNULL(tmp.wSysStage, mce.wSysStage),
				wUpdBy = ISNULL(tmp.wUpdBy, mce.wUpdBy),
				wUpdDt = dbo.fnUTC8Now()
			FROM [dbo].[eCustExternalRoll] [mce]
			INNER JOIN #sDataSet tmp
				ON mce.RowID = tmp.RowID
		END
		ELSE IF @pActionType = 'D'
		BEGIN
			DELETE [dbo].[eCustExternalRoll]
			WHERE RowID IN (
					SELECT RowID
					FROM #sDataSet
					);
		END

		-- Return RowID affected
		SELECT TOP 1 @pReturnRID = RowID
		FROM #sDataSet;

		SELECT RowID = RowID
		FROM #sDataSet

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

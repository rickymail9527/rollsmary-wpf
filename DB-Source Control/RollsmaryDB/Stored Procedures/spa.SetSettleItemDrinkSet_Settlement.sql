SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

/**** eSettleItemDrinkSet ****/
CREATE PROCEDURE [spa].[SetSettleItemDrinkSet_Settlement] (
	@pXML XML,
	@pActionType CHAR(1), -- I/U/D
	@pMainCompNo INT,
	@pNonceToken VARCHAR(64),
	@pErrCode INT = 0 OUTPUT,
	@pErrMsg NVARCHAR(200) OUTPUT
	)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sThisTableName VARCHAR(50) = 'eSettleItemDrinkSet', -- For RowID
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

	--  eSettleItemDrinkSet
	SELECT wRowNum = ROW_NUMBER() OVER (
			ORDER BY RowID
			),
		*
	INTO #sDataSet
	FROM OPENXML(@sDocHandle, 'DataSet/Record', 1) WITH (
			RowID BIGINT,
			wCompNo INT,
			wCurrCode VARCHAR(3),
			wAgentCodeIn VARCHAR(14),
			wShareGrp NVARCHAR(20), 
			wRollTypeCode VARCHAR(5),
			wDefaultPoint DECIMAL(18,4),
			wDefaultCommRate DECIMAL(18,4),
			wStatus CHAR(1), 
			wIsDivestment CHAR(1),
			wUpdBy BIGINT,
			wTerminationDate DATETIME2,
			wCageCodeIn VARCHAR(14)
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
			SELECT * FROM #sDataSet
			WHILE @sRuningIndex <= @sRecCount
			BEGIN
				EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT

				UPDATE #sDataSet
				SET RowID = @sRowID
				WHERE wRowNum = @sRuningIndex

				SET @sRuningIndex = @sRuningIndex + 1;
			END

			INSERT INTO [dbo].[eSettleItemDrinkSet]
			     ( [RowID] ,
			       [wCompNo] ,
			       [wCurrCode] ,
			       [wAgentCodeIn] ,
			       [wShareGrp] ,
				   [wRollTypeCode],
			       [wDefaultPoint] ,
				   [wDefaultCommRate] ,
			       [wStatus] ,
			       [wIsDivestment] ,
			       [wCrtDt] ,
			       [wUpdBy] ,
			       [wUpdDt] ,
			       [wTerminationDate],
				   [wCageCodeIn]
				 )
			SELECT [RowID] ,
			       [wCompNo] ,
			       [wCurrCode] ,
			       [wAgentCodeIn] ,
			       '' ,
				   [wRollTypeCode],
			       [wDefaultPoint] ,
				   [wDefaultCommRate] ,
			       [wStatus] ,
			       [wIsDivestment] ,
			       dbo.fnUTC8Now() ,
			       [wUpdBy] ,
			       dbo.fnUTC8Now() ,
			       NULL,
				   wCageCodeIn
			FROM #sDataSet
		END
		ELSE IF @pActionType = 'U'
		BEGIN
			UPDATE esids
			SET esids.wCompNo = ISNULL(tmp.wCompNo, esids.wCompNo),
				esids.wCurrCode = ISNULL(tmp.wCurrCode, esids.wCurrCode),
				esids.wAgentCodeIn = ISNULL(tmp.wAgentCodeIn, esids.wAgentCodeIn),
				esids.wShareGrp = ISNULL(tmp.wShareGrp, esids.wShareGrp),
				esids.wRollTypeCode = ISNULL(tmp.wRollTypeCode, esids.wRollTypeCode),
				esids.wDefaultPoint = ISNULL(tmp.wDefaultPoint, esids.wDefaultPoint),
				esids.wDefaultCommRate = ISNULL(tmp.wDefaultCommRate, esids.wDefaultCommRate),
				esids.wStatus = ISNULL(tmp.wStatus, esids.wStatus),
				esids.wUpdBy = ISNULL(tmp.wUpdBy, esids.wUpdBy),
				esids.wUpdDt = dbo.fnUTC8Now(),
				esids.wTerminationDate = ISNULL(tmp.wTerminationDate, esids.wTerminationDate),
				esids.wCageCodeIn = ISNULL(tmp.wCageCodeIn, esids.wCageCodeIn)
			FROM dbo.eSettleItemDrinkSet esids
			INNER JOIN #sDataSet tmp
				ON esids.RowID = tmp.RowID
		END
		ELSE IF @pActionType = 'D'
		BEGIN
			DELETE [dbo].[eSettleItemDrinkSet]
			WHERE RowID IN (
					SELECT RowID
					FROM #sDataSet
					);
		END

		-- Return RowID affected
		--SELECT TOP 1 @pReturnRID = RowID
		--FROM #sDataSet;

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

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

/**** eTelebetTranCheckOut ****/
CREATE PROCEDURE [spa].[SetTelebetTranCheckOut] (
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

	DECLARE @sThisTableName VARCHAR(50) = 'eTelebetTranCheckOut', -- For RowID
		@sBeginTranCount INT = 0,
		@sRecCount INT = 0,
		@sRuningIndex INT = 1,
		@sRowID BIGINT = 0,
		@sDocHandle INT
	DECLARE @sReturnRowID TABLE (RowID BIGINT)
	
	--DBML
	/*
	SELECT RowID FROM @sReturnRowID
	RETURN;
	*/
	SET @sBeginTranCount = @@trancount;

	SELECT @pErrCode = 0,
		@pErrMsg = '';

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML

	--  eCustExternalRollDtl
	SELECT wRowNum = ROW_NUMBER() OVER (
			ORDER BY RowID
			),
		*
	INTO #sDataSet_TelebetTranCheckOut
	FROM OPENXML(@sDocHandle, 'DataSet/Record', 1) WITH (
			RowID BIGINT,
			wZoneCD VARCHAR(5),
			wCompNo INT,
			wCageCodeIn VARCHAR(14),
			wCurDateTime DATETIME2(7),
			wSessionID BIGINT,
			wSeqNo int,
			wCapital numeric(18, 4),
			wCapital_C numeric(18, 4),
			wCapital_S numeric(18, 4),
			wCapital_I numeric(18, 4),
			wCapital_CI numeric(18, 4),
			wCapital_MI numeric(18, 4),
			wRolling numeric(18, 4),
			wTableCheckOutAmt numeric(18, 4),
			wWinLoss numeric(18, 4),
			wTips numeric(18, 4),
			wPropsChipRollTranRid BIGINT,
			wFundInAmt numeric(18, 4),
			wWithdrawal_Capital numeric(18, 4),
			wWithdrawal_Win numeric(18, 4),
			wIsExit CHAR(1),
			wType VARCHAR(10)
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
			UPDATE #sDataSet_TelebetTranCheckOut
			SET RowID = 0;

			SELECT @sRecCount = COUNT(*)
			FROM #sDataSet_TelebetTranCheckOut

			WHILE @sRuningIndex <= @sRecCount
			BEGIN
				EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT

				UPDATE #sDataSet_TelebetTranCheckOut
				SET RowID = @sRowID
				WHERE wRowNum = @sRuningIndex

				SET @sRuningIndex = @sRuningIndex + 1;
			END

			UPDATE dst
			SET dst.wCompNo = mtcs.wCompNo,
				dst.wCageCodeIn = mtcs.wCageCodeIn
			FROM #sDataSet_TelebetTranCheckOut dst
			LEFT JOIN dbo.mTelebetCompSet mtcs 
				ON mtcs.wZoneCD = dst.wZoneCD

			INSERT INTO [dbo].[eTelebetTranCheckOut]
			        ( [RowID] ,
			          [wCompNo] ,
			          [wCageCodeIn] ,
			          [wCurDateTime] ,
			          [wSessionID] ,
			          [wSeqNo] ,
			          [wCapital] ,
			          [wCapital_C] ,
			          [wCapital_S] ,
			          [wCapital_I] ,
			          [wCapital_CI] ,
			          [wCapital_MI] ,
			          [wRolling] ,
			          [wTableCheckOutAmt] ,
			          [wWinLoss] ,
			          [wTips],
					  [wPropsChipRollTranRid],
					  [wFundInAmt],
					  [wWithdrawal_Capital],
					  [wWithdrawal_Win],
					  [wIsExit],
					  wType
			        )
			SELECT [RowID] ,
			    [wCompNo] ,
			    [wCageCodeIn] ,
			    dbo.fnUTC8Now() ,
			    [wSessionID] ,
			    [wSeqNo] ,
			    [wCapital] ,
			    [wCapital_C] ,
			    [wCapital_S] ,
			    [wCapital_I] ,
			    [wCapital_CI] ,
			    [wCapital_MI] ,
			    [wRolling] ,
			    [wTableCheckOutAmt] ,
			    [wWinLoss] ,
			    [wTips],
				[wPropsChipRollTranRid],
				ISNULL([wFundInAmt], 0),
				ISNULL([wWithdrawal_Capital], 0),
				ISNULL([wWithdrawal_Win], 0),
				ISNULL([wIsExit], 'N'),
				ISNULL(wType, '')
			FROM #sDataSet_TelebetTranCheckOut
		END

		-- Return RowID affected
		SELECT RowID = RowID
		FROM #sDataSet_TelebetTranCheckOut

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

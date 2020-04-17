SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

/**** ePropsChipTran ****/
CREATE PROCEDURE [spa].[SetPropsChipTran] (
	@pXML XML,
	@pActionType CHAR(1), -- I/U/D
	@pMainCompNo INT,
	@pNonceToken VARCHAR(64),
	@pUpdBy BIGINT,
	@pErrCode INT = 0 OUTPUT,
	@pErrMsg NVARCHAR(200) OUTPUT,
	@pReturnRID BIGINT OUTPUT
	)
AS
BEGIN
	SET NOCOUNT ON;

	--dbml use
	DECLARE @sReturnRowID TABLE (RowID BIGINT)
	--select RowID from @sReturnRowID return;

	DECLARE @sThisTableName VARCHAR(50) = 'ePropsChipTran', -- For RowID
		@sBeginTranCount INT = 0,
		@sRecCount INT = 0,
		@sRuningIndex INT = 1,
		@sRowID BIGINT = 0,
		@sDocHandle INT
	

	SET @sBeginTranCount = @@trancount;

	SELECT @pErrCode = 0,
		@pErrMsg = '';

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML

	--  ePropsChipTran
	SELECT wRowNum = ROW_NUMBER() OVER (
			ORDER BY RowID
			),
		*
	INTO #sDataSet
	FROM OPENXML(@sDocHandle, 'DataSet/Record', 1) WITH (
		RowID BIGINT,
		wCompNo INT,
		wCageCodeIn VARCHAR(14),
		--2019-02-19 OP#25666 Feature [SCM] 因聯盟E城後晨麗只有一隻籌碼(E城碼)玩好E投及電投所以要在道具碼管理中加入(遊戲類)方便分開2個不同的遊戲 ePropsChipTran add wPlayType
		wEPlayType VARCHAR(10),
		wType VARCHAR(20),
		wDate DATE,
		wShift CHAR(1),
		wTranType VARCHAR(2),
		wChipCode VARCHAR(10),
		wCurrCode VARCHAR(3),
		wAmount NUMERIC(18, 4),
		wRemark NVARCHAR(500),
		wChipTranRid BIGINT,
		wRollTranRid BIGINT,
		wResponseStatus char(1),
		wUpdBy bigint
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

			INSERT INTO [dbo].[ePropsChipTran]
			        ( [RowID] ,
					  [wCompNo],
					  [wCageCodeIn],
					  [wEPlayType],
					  [wType],
			          [wDate] ,
			          [wCurDateTime] ,
			          [wShift] ,
					  [wTranType] ,
			          [wChipCode] ,
			          [wCurrCode] ,
			          [wAmount] ,
					  [wRemark],
			          [wUpdBy] ,
			          [wUpdDt]
			        )
			SELECT RowID ,
				   wCompNo,
				   wCageCodeIn,
				   wEPlayType,
				   wType,
                   wDate ,
                   dbo.fnUTC8Now() ,
                   wShift ,
				   wTranType,
                   wChipCode ,
                   wCurrCode ,
                   wAmount,
				   wRemark,
				   @pUpdBy,
				   dbo.fnUTC8Now()
			FROM #sDataSet
		END
		ELSE IF @pActionType = 'U'
		BEGIN
			UPDATE epct
			SET wRemark = ISNULL(tmp.wRemark, epct.wRemark),
				wRollTranRid = ISNULL(tmp.wRollTranRid, epct.wRollTranRid),
				wChipTranRid = ISNULL(tmp.wChipTranRid, epct.wChipTranRid),
				wResponseStatus = ISNULL(tmp.wResponseStatus, epct.wResponseStatus),
				wUpdBy = ISNULL(tmp.wUpdBy, epct.wUpdBy),
				wUpdDt = dbo.fnUTC8Now()
			FROM [dbo].[ePropsChipTran] [epct]
			INNER JOIN #sDataSet tmp
				ON epct.RowID = tmp.RowID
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

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

/****
Only Update Rove Ref No in eIOUTran
****/
CREATE PROCEDURE [spa].[SetIOUTranRoveRefNo] (
	@pXML XML,
	@pMainCompNo INT,
	@pUpdBy BIGINT,
	@pErrCode INT = 0 OUTPUT,
	@pErrMsg NVARCHAR(200) OUTPUT
	)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE 
		@sBeginTranCount INT = 0,
		@sDocHandle INT

	--DECLARE @sRtn TABLE (RowID BIGINT);

 --   SELECT RowID FROM @sRtn AS sr; RETURN;
	SET @sBeginTranCount = @@trancount;

	SELECT @pErrCode = 0,
		@pErrMsg = '';

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT,
		@pXML;

	--  eIOUTran
	SELECT *
	INTO #sDataSet_SetIOUTranRoveRefNo
	FROM OPENXML(@sDocHandle, 'DataSet/Record', 1) WITH (
			RowID BIGINT,
			wRoveRefNo VARCHAR(30)
			);
			
	-- better don't put everything within try, for example
	-- getting mSysTable value
	-- getting currency, period, mCompany ...
	BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking
		IF @sBeginTranCount = 0
		BEGIN
			BEGIN TRAN;
		END;

		UPDATE eit
			SET eit.wRoveRefNo = ISNULL(tmp.wRoveRefNo, eit.wRoveRefNo),
				eit.wRoveUpdDt = dbo.fnUTC8Now(),
				eit.wRoveUpdBy = ISNULL(@pUpdBy, eit.wUpdBy)
			FROM dbo.eIOUTran eit
			INNER JOIN #sDataSet_SetIOUTranRoveRefNo tmp
				ON eit.RowID = tmp.RowID

		SELECT RowID = RowID
		FROM #sDataSet_SetIOUTranRoveRefNo;

		IF @sBeginTranCount = 0
			AND @@trancount > 0
		BEGIN
			COMMIT;
		END;
	END TRY

	BEGIN CATCH
		DECLARE @sErrorNum INT,
			@sCatchErrorMessage NVARCHAR(4000),
			@xstate INT,
			@sProcedureName VARCHAR(100),
			@sRtnCodeLog INT,
			@sErrMessageLog NVARCHAR(4000);

		SELECT @sErrorNum = ERROR_NUMBER(),
			@sCatchErrorMessage = ERROR_MESSAGE(),
			@xstate = XACT_STATE(),
			@sProcedureName = OBJECT_NAME(@@PROCID);

		IF ISNULL(@pErrCode, 0) = 0
		BEGIN
			SET @pErrCode = 999;
		END;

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
		END;

		-- Write Log
		EXEC spa.WriteErrorLog @pMainCompNo,
			@pMainCompNo,
			@sProcedureName,
			@pErrMsg,
			@sRtnCodeLog OUTPUT,
			@sErrMessageLog OUTPUT;
	END CATCH;

	EXEC sp_xml_removedocument @sDocHandle;

	IF OBJECT_ID('tempdb..#sDataSet_SetIOUTranRoveRefNo') IS NOT NULL
		DROP TABLE #sDataSet_SetIOUTranRoveRefNo;
END;
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetProcessCurrencyRate] (
	@pXML XML
	,@pMainCompNo INT
	,@pNonceToken VARCHAR(64)
	,@pErrCode INT = 0 OUTPUT
	,@pErrMsg NVARCHAR(200) OUTPUT
	,@pReturnRID		BIGINT OUTPUT
	)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sBeginTranCount INT = 0
		,@sRecCount INT = 0
		,@sRuningIndex INT = 1
		,@sRowID BIGINT = 0
		,@sDocHandle INT

	SET @sBeginTranCount = @@trancount;

	SELECT @pErrCode = 0
		,@pErrMsg = '';

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT
		,@pXML

	SELECT wRowNum = ROW_NUMBER() OVER (
			ORDER BY RowID
			)
		,*
	INTO #sDataSet
	FROM OPENXML(@sDocHandle, 'DataSet/Record', 1) WITH (
			RowID BIGINT
			,wCompNo INT
			,wCageCodeIn VARCHAR(14)
			,wCurrCode VARCHAR(3)
			,wCName NVARCHAR(20)
			,wEName NVARCHAR(20)
			,wPeriodCodeIn VARCHAR(14)
			,wYearMth VARCHAR(6)
			,wFxRate NUMERIC(12,6)
			,wFxRateDivide NUMERIC(12,6)
			,wToCurrCode VARCHAR(3)
			,wUpdBy BIGINT
			,wUpdDt DATETIME2
			,wType VARCHAR(10)
			,wDate DATE
			)

	DECLARE @sDataCount INT

	DECLARE @TmpRowID BIGINT,
			@TmpType VARCHAR(10),
			@TmpDate DATE,
			@TmpYearMth VARCHAR(6),
			@TmpCurrCode VARCHAR(3),
			@TmpToCurrCode VARCHAR(3),
			@sXMLStr NVARCHAR(MAX)

	SET @sDataCount = (
			SELECT count(*)
			FROM #sDataSet
			)

	IF @sDataCount <> 1
	BEGIN
		RAISERROR (
				'Invalid CurrencyRate Data'
				,16
				,1
				);
	END

	SELECT TOP 1 @TmpType = sds.wType, 
		@TmpDate = sds.wDate,
		@TmpYearMth = sds.wYearMth,
		@TmpCurrCode = sds.wCurrCode,
		@TmpToCurrCode = sds.wToCurrCode
	FROM #sDataSet sds

	-- Check the currency is already exist then change the @pActionType to 'U'
	IF (SELECT COUNT(1)
		FROM dbo.mCurrencyPeriod mcp
		WHERE mcp.wType = @TmpType
			AND mcp.wCurrCode = @TmpCurrCode
			AND mcp.wToCurrCode = @TmpToCurrCode
			AND (
				(
					mcp.wYearMth = @TmpYearMth
					AND @TmpType = 'MONTH'
					)
				OR (
					mcp.wDate = @TmpDate
					AND @TmpType = 'DATE'
					)
				)
		) > 0
	BEGIN
		-- Already exist
		RAISERROR (
				'Already exist the combination.'
				,16
				,1
				);
	END

	BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking
		IF @sBeginTranCount = 0
		BEGIN
			BEGIN TRAN
		END

		DECLARE @sRid BIGINT
		DECLARE @sIsNewCurrency VARCHAR(1)
		DECLARE @sCnt INT

		SET @sIsNewCurrency = 'Y'

		SELECT @sCnt = count(*)
		FROM dbo.mCurrency mc
		INNER JOIN #sDataSet sds
			ON mc.wCurrCode = sds.wCurrCode

		IF @sCnt > 0
		BEGIN
			SET @sIsNewCurrency = 'N'
		END

		-- mCurrencyPeriod _dataPeriod = new mCurrencyPeriod();
		IF @sIsNewCurrency = 'Y'
		BEGIN
			EXEC spa.GetRowId @pMainCompNo
				,'mCurrency'
				,@sRid OUTPUT

			INSERT INTO dbo.mCurrency (
				RowID
				,wCompNo
				,wCageCodeIn
				,wCurrCode
				,wCName
				,wEName
				,wUpdBy
				,wUpdDt
				)
			SELECT TOP 1 @sRid -- RowID - bigint
				,sds.wCompNo -- wCompNo - int
				,sds.wCageCodeIn -- wCageCodeIn - varchar
				,sds.wCurrCode -- wCurrCode - char
				,sds.wCName -- wCName - nvarchar
				,sds.wEName -- wEName - nvarchar
				,sds.wUpdBy -- wUpdBy - bigint
				,GETDATE() -- wUpdDt - datetime2
			FROM #sDataSet sds

			EXEC spa.GetRowId @pMainCompNo
				,'mCurrencyPeriod'
				,@sRid OUTPUT

			INSERT INTO dbo.mCurrencyPeriod (
				RowID
				,wCompNo
				,wCageCodeIn
				,wCurrCode
				,wPeriodCodeIn
				,wFxRate
				,wFxRateDivide
				,wToCurrCode
				,wYearMth
				,wUpdBy
				,wUpdDt
				,wType
				,wDate
				)
			SELECT TOP 1 @sRid -- RowID - bigint
				,sds.wCompNo -- wCompNo - int
				,sds.wCageCodeIn -- wCageCodeIn - varchar
				,sds.wCurrCode -- wCurrCode - char
				,'' -- wPeriodCodeIn - char
				,1 -- wFxRate - numeric
				,1 -- wFxRateDivide - numeric
				,sds.wCurrCode -- wToCurrCode - char
				,'' -- wYearMth - varchar
				,sds.wUpdBy -- wUpdBy - bigint
				,GETDATE() -- wUpdDt - datetime2
				,sds.wType
				,sds.wDate
			FROM #sDataSet sds
		END

		DECLARE @sCurrCode CHAR(3)
		DECLARE @sToCurrCode CHAR(3)

		SELECT @sCurrCode = sds.wCurrCode
			,@sToCurrCode = sds.wToCurrCode
		FROM #sDataSet sds

		IF @sCurrCode <> @sToCurrCode
		BEGIN
			SELECT @sCnt = count(*)
			FROM dbo.mCurrencyPeriod mcp
			WHERE mcp.wCurrCode = @sCurrCode
				AND mcp.wToCurrCode = @sToCurrCode
				AND mcp.wYearMth = ''

			IF @sCnt <= 0
			BEGIN
				EXEC spa.GetRowId @pMainCompNo
					,'mCurrencyPeriod'
					,@sRid OUTPUT

				INSERT INTO dbo.mCurrencyPeriod (
					RowID
					,wCompNo
					,wCageCodeIn
					,wCurrCode
					,wPeriodCodeIn
					,wFxRate
					,wFxRateDivide
					,wToCurrCode
					,wYearMth
					,wUpdBy
					,wUpdDt
					,wType
					,wDate
					)
				SELECT TOP 1 @sRid -- RowID - bigint
					,sds.wCompNo -- wCompNo - int
					,sds.wCageCodeIn -- wCageCodeIn - varchar
					,sds.wCurrCode -- wCurrCode - char
					,'' -- wPeriodCodeIn - char
					,sds.wFxRate -- wFxRate - numeric
					,sds.wFxRateDivide -- wFxRateDivide - numeric
					,sds.wToCurrCode -- wToCurrCode - char
					,'' -- wYearMth - varchar
					,sds.wUpdBy -- wUpdBy - bigint
					,GETDATE() -- wUpdDt - datetime2
					,sds.wType
					,sds.wDate
				FROM #sDataSet sds				
			END 
			ELSE BEGIN

				SET @sXMLStr = '';
				SET @sXMLStr = (SELECT TOP 1
					sds.wCompNo -- wCompNo - int
					,sds.wCageCodeIn -- wCageCodeIn - varchar
					,sds.wCurrCode -- wCurrCode - char
					,'' AS wPeriodCodeIn -- wPeriodCodeIn - char
					,sds.wFxRate -- wFxRate - numeric
					,sds.wFxRateDivide -- wFxRateDivide - numeric
					,sds.wToCurrCode -- wToCurrCode - char
					,sds.wYearMth -- wYearMth - varchar
					,sds.wUpdBy -- wUpdBy - bigint
					,GETDATE() AS wUpdDt -- wUpdDt - datetime2
					,sds.wType
					,sds.wDate
				FROM #sDataSet sds
				FOR XML RAW('Record'), ROOT('DataSet'))

				IF ISNULL(@sXMLStr,'') != ''
				BEGIN
					--------------------EXEC Update ForeignTran --------------------------
					EXEC spa.SetCurrencyPeriod @sXMLStr, 'I', @pMainCompNo, @pNonceToken,@pErrCode output,@pErrMsg output;
					
					IF @pErrCode > 0 BEGIN
					RAISERROR ('Insert mCurrencyPeriod ERROR', 16, 1);
					END
				END
			END
		END
		ELSE BEGIN
			SET @sXMLStr = '';
			SET @sXMLStr = (SELECT TOP 1
				sds.wCompNo -- wCompNo - int
				,sds.wCageCodeIn -- wCageCodeIn - varchar
				,sds.wCurrCode -- wCurrCode - char
				,'' AS wPeriodCodeIn -- wPeriodCodeIn - char
				,sds.wFxRate -- wFxRate - numeric
				,sds.wFxRateDivide -- wFxRateDivide - numeric
				,sds.wToCurrCode -- wToCurrCode - char
				,sds.wYearMth -- wYearMth - varchar
				,sds.wUpdBy -- wUpdBy - bigint
				,GETDATE() AS wUpdDt -- wUpdDt - datetime2
				,sds.wType -- wType -varchar
				,sds.wDate -- wDate -date
			FROM #sDataSet sds
			FOR XML RAW('Record'), ROOT('DataSet'))

			IF ISNULL(@sXMLStr,'') != ''
			BEGIN
				--------------------EXEC Update ForeignTran --------------------------
				EXEC spa.SetCurrencyPeriod @sXMLStr, 'I', @pMainCompNo, @pNonceToken,@pErrCode output,@pErrMsg output;
					
				IF @pErrCode > 0 BEGIN
				RAISERROR ('Insert mCurrencyPeriod ERROR', 16, 1);
				END
			END
		END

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
		DECLARE @sErrorNum INT
			,@sCatchErrorMessage NVARCHAR(4000)
			,@xstate INT
			,@sProcedureName VARCHAR(100)
			,@sRtnCodeLog INT
			,@sErrMessageLog NVARCHAR(4000)

		SELECT @sErrorNum = ERROR_NUMBER()
			,@sCatchErrorMessage = ERROR_MESSAGE()
			,@xstate = XACT_STATE()
			,@sProcedureName = OBJECT_NAME(@@PROCID)

		IF ISNULL(@pErrCode, 0) = 0
		BEGIN
			SET @pErrCode = 999;
		END

		SET @pErrMsg = CONCAT (
				@pErrMsg
				,CHAR(10)
				,'('
				,@sErrorNum
				,') '
				,@sCatchErrorMessage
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
		EXEC spa.WriteErrorLog @pMainCompNo
			,@pMainCompNo
			,@sProcedureName
			,@pErrMsg
			,@sRtnCodeLog OUTPUT
			,@sErrMessageLog OUTPUT
	END CATCH

	EXEC sp_xml_removedocument @sDocHandle
END
GO

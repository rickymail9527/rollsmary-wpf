SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

/**** mCustExternal ****/
CREATE PROCEDURE [spa].[SetTelebetTran] (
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

	DECLARE @sThisTableName VARCHAR(50) = 'eTelebetTran', -- For RowID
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
	--*/
	SET @sBeginTranCount = @@trancount;

	SELECT @pErrCode = 0,
		@pErrMsg = '';

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML

	--  eCustExternalRoll
	SELECT wRowNum = ROW_NUMBER() OVER (
			ORDER BY RowID
			),
		*
	INTO #sDataSet_TelebetTran
	FROM OPENXML(@sDocHandle, 'DataSet/Record', 1) WITH (
			RowID BIGINT,
			wCompNo INT,
			wCageCodeIn varchar(14),
			wDate DATE,
			wShift CHAR(1),
			wCurDateTime DATETIME2(7),
			wAgentCodeIn VARCHAR(14),
			wCustomerRid BIGINT,
			wTelbTranVer int,
			wSessionID bigint,
			wRollTranRid BIGINT,
			wCurrCode VARCHAR(3),
			wChipCode VARCHAR(10),
			wTotRollingAmt NUMERIC(18,4),
			wTotWinLoss NUMERIC(18,4),
			wStatus CHAR(1),
			wSysStage VARCHAR(5),
			wUpdBy BIGINT,
			wUpdDt datetime2(7),
			wRatio NUMERIC(18,4)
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
			UPDATE #sDataSet_TelebetTran
			SET RowID = 0;

			SELECT @sRecCount = COUNT(*)
			FROM #sDataSet_TelebetTran

			WHILE @sRuningIndex <= @sRecCount
			BEGIN
				EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT

				UPDATE #sDataSet_TelebetTran
				SET RowID = @sRowID
				WHERE wRowNum = @sRuningIndex

				SET @sRuningIndex = @sRuningIndex + 1;
			END

			INSERT INTO dbo.eTelebetTran (
				RowID,
				wCompNo,
				wCageCodeIn,
				wDate,
				wShift,
				wCurDateTime,
				wAgentCodeIn,
				wCustomerRid,
				wTelbTranVer,
				wSessionID,
				wRollTranRid,
				wCurrCode,
				wChipCode,
				wTotRollingAmt,
				wTotWinLoss,
				wStatus,
				wSysStage,
				wUpdBy,
				wUpdDt,
				wRatio
				)
			SELECT RowID,
				wCompNo,
				wCageCodeIn,
				wDate,
				wShift,
				wCurDateTime,
				wAgentCodeIn,
				wCustomerRid,
				wTelbTranVer,
				wSessionID,
				wRollTranRid,
				wCurrCode,
				wChipCode,
				wTotRollingAmt,
				wTotWinLoss,
				wStatus,
				wSysStage,
				wUpdBy,
				dbo.fnUTC8Now(),
				ISNULL(wRatio,0)
			FROM #sDataSet_TelebetTran
		END
		ELSE IF @pActionType = 'U'
		BEGIN
			DECLARE @sXMLStr xml

			;WITH cteTelebetLastFundIn AS (
				SELECT  ettd.wTelebetTranRid, max(ettd.wCurDateTime) AS wCurDateTime FROM dbo.eTelebetTranDtl ettd
				INNER JOIN #sDataSet_TelebetTran tmp ON tmp.RowID = ettd.wTelebetTranRid
				WHERE ettd.wType = 'FUND_IN'
				GROUP BY wTelebetTranRid
			)
			SELECT @sXMLStr = (
			SELECT ect.RowID,ect.wCompNo,ect.wCageCodeIn,ect.wDate,ect.wCurDateTime,
	                    ect.wShift,ect.wOrgDate,ect.wCounter,ect.wTranType,ect.wAgentCodeIn,
	                    ect.wDepositor,ect.wRefNo,ect.wChipCode,ect.wCashChip,ect.wNNChip,
	                    ect.wCashChip_ToNew,ect.wNNChip_ToNew,ect.wStoreType,ect.wType,
						(ect.wRemark + N'[入場編號:' + cast(ISNULL(tmp.wSessionID, tt.wSessionID) AS nvarchar(20)) +']') AS wRemark,
	                    ect.wStatus,ect.wLastSettleDate,ect.wTotSetAmt_NN,ect.wPeriodCodeIn,
	                    ect.wPrtPage,ect.wPrtRow,ect.wLinkRefNo,ect.wGuid,ect.wUpdBy,
	                    ect.wUpdDt,ect.wGrpTotAmt_Cash,ect.wIsInternal,ect.wIsInterest,ect.wInterestYearMth,
	                    ect.wAuthBy,ect.wIOURefNo,ect.wGuidType,ect.wCustomerRid,ect.wSettleInstantTranNo,
	                    ect.wCurrCode,ect.wFxRate,ect.wMonthlyRowID,ect.wToken,ect.wIsTransfer, 
						(ect.wSysRemark + N'[入場編號:' + cast(ISNULL(tmp.wSessionID, tt.wSessionID) AS nvarchar(20)) +']') AS wSysRemark
			FROM  dbo.eTelebetTran tt
			INNER JOIN #sDataSet_TelebetTran tmp
				ON tt.RowID = tmp.RowID
			INNER JOIN cteTelebetLastFundIn cte ON cte.wTelebetTranRid = tmp.RowID
			INNER JOIN dbo.eTelebetTranDtl ettd ON cte.wCurDateTime = ettd.wCurDateTime AND cte.wTelebetTranRid = ettd.wTelebetTranRid AND ettd.wType = 'FUND_IN'
			INNER JOIN dbo.eChipTran ect ON ect.wGuid = ettd.wGuid
			WHERE tmp.wSysStage = '203' AND tt.wSysStage <> tmp.wSysStage
			FOR XML RAW('Record'),ROOT('DataSet'))

			DECLARE @sChipTranRowID bigint

			EXEC [spa].[SetChipTran] @sXMLStr, 'U', @pMainCompNo, @pNonceToken,'N',@sChipTranRowID OUTPUT, @pErrCode OUTPUT, @pErrMsg OUTPUT

			UPDATE tt
			SET RowID = ISNULL(tmp.RowID, tt.RowID),
				wCompNo = ISNULL(tmp.wCompNo, tt.wCompNo),
				wCageCodeIn = ISNULL(tmp.wCageCodeIn, tt.wCageCodeIn),
				wDate = ISNULL(tmp.wDate, tt.wDate),
				wShift = ISNULL(tmp.wShift, tt.wShift),
				wCurDateTime = ISNULL(tmp.wCurDateTime, tt.wCurDateTime),
				wAgentCodeIn = ISNULL(tmp.wAgentCodeIn, tt.wAgentCodeIn),
				wCustomerRid = ISNULL(tmp.wCustomerRid, tt.wCustomerRid),
				wTelbTranVer = ISNULL(tmp.wTelbTranVer, tt.wTelbTranVer),
				wSessionID = ISNULL(tmp.wSessionID, tt.wSessionID),
				wRollTranRid = ISNULL(tmp.wRollTranRid, tt.wRollTranRid),
				wCurrCode = ISNULL(tmp.wCurrCode, tt.wCurrCode),
				wChipCode = ISNULL(tmp.wChipCode, tt.wChipCode),
				wTotRollingAmt = ISNULL(tmp.wTotRollingAmt, tt.wTotRollingAmt),
				wTotWinLoss = ISNULL(tmp.wTotWinLoss, tt.wTotWinLoss),
				wStatus = ISNULL(tmp.wStatus, tt.wStatus),
				wSysStage = ISNULL(tmp.wSysStage, tt.wSysStage),
				wUpdBy = ISNULL(tmp.wUpdBy, tt.wUpdBy),
				wUpdDt = dbo.fnUTC8Now(),
				wRatio = ISNULL(tmp.wRatio,tt.wRatio)
			FROM dbo.eTelebetTran tt
			INNER JOIN #sDataSet_TelebetTran tmp
				ON tt.RowID = tmp.RowID
		END
		ELSE IF @pActionType = 'D'
		BEGIN
			DELETE dbo.eTelebetTran
			WHERE RowID IN (
					SELECT RowID
					FROM #sDataSet_TelebetTran
					);
		END

		-- Return RowID affected
		SELECT TOP 1 @pReturnRID = RowID
		FROM #sDataSet_TelebetTran;
		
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

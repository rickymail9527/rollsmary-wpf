SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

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
	
	--DBML
	/*
	SELECT RowID FROM @sReturnRowID
	RETURN;
	--*/
	SET @sBeginTranCount = @@trancount;

	IF ISNULL(@pActionType,'') <> 'I' AND ISNULL(@pActionType,'') <>'U'AND ISNULL(@pActionType,'') <> 'D' BEGIN
		SET @pActionType = 'U'
	END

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
			wCompNo INT,
			wCageCodeIn VARCHAR(14),
			wTelebetTranRid BIGINT,
			wCurDateTime DATETIME2(7),
			wType VARCHAR(20),
			wAmount NUMERIC(18,4),
			wAmount_C NUMERIC(18,4),
			wAmount_S NUMERIC(18,4),
			wAmount_I NUMERIC(18,4),
			wAmount_CI NUMERIC(18,4),
			wAmount_MI NUMERIC(18,4),
			wSysStatus CHAR(1),
			wResponseStatus CHAR(1),
			wHoldRefNo VARCHAR(15),
			wBPlayRefNo varchar(15),
			wIOUGuid varchar(30),
			wGuid VARCHAR(30),
			wUpdBy BIGINT,
			wUpdDt datetime2(7),
			wAgentTotCustCurTableBal_HKD NUMERIC(18,4),
			wAgentTotCustCurTableBal_CNY NUMERIC(18,4),
			wAgentTotCustCurTableBal_PHP NUMERIC(18,4),
			wWithdrawal_Capital NUMERIC(18,4),
			wWithdrawal_Win NUMERIC(18,4),
			wRefRid BIGINT,
			wCustCurTableBal NUMERIC(18,4)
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
				[wCompNo],
				[wCageCodeIn],
				[wTelebetTranRid],
				[wCurDateTime],
				[wType],
				[wAmount],
				[wAmount_C],
				[wAmount_S],
				[wAmount_I],
				[wAmount_CI],
				[wAmount_MI],				
				[wSysStatus],
				[wResponseStatus],
				[wHoldRefNo],
				[wBPlayRefNo],
				[wIOUGuid],
				[wGuid],
				[wUpdBy],
				[wUpdDt],
				[wAgentTotCustCurTableBal_HKD],
				[wAgentTotCustCurTableBal_CNY],
				[wAgentTotCustCurTableBal_PHP],
				[wWithdrawal_Capital],
				[wWithdrawal_Win],
				[wRefRid],
				[wCustCurTableBal]
				)
			SELECT [RowID],
				[wCompNo],
				[wCageCodeIn],
				[wTelebetTranRid],
				[wCurDateTime],
				[wType],
				[wAmount],
				[wAmount_C],
				[wAmount_S],
				[wAmount_I],
				[wAmount_CI],
				[wAmount_MI],	
				[wSysStatus],
				[wResponseStatus],
				[wHoldRefNo],
				[wBPlayRefNo],
				[wIOUGuid],
				[wGuid],
				[wUpdBy],
				dbo.fnUTC8Now(),
				[wAgentTotCustCurTableBal_HKD],
				[wAgentTotCustCurTableBal_CNY],
				[wAgentTotCustCurTableBal_PHP],
				[wWithdrawal_Capital],
				[wWithdrawal_Win],
				[wRefRid],
				[wCustCurTableBal]
			FROM #sDataSet_TelebetTranDtl
		END
		ELSE IF @pActionType = 'U'
		BEGIN
			;WITH 
			--cteUpdateHoldRefNo AS (
			--	SELECT tmp.RowID, tmp.wIOURefNo
			--	FROM #sDataSet_TelebetTranDtl tmp
			--	INNER JOIN eTelebetTranDtl ttd ON ttd.RowID = tmp.RowID
			--	WHERE ISNULL(ttd.wHoldRefNo,'') <> ISNULL(tmp.wHoldRefNo,'')
			--) ,
			cteAmount as (
				SELECT 
					cuhrn.RowID,
					SUM(CASE WHEN iou.wRollSource IN ('CAPITAL','CAPITAL_M','MTHINT_M','MASTER','CREDIT','HOLD_COMM') THEN iou.wAmount ELSE 0 END) AS wAmount_S, -- 'HOLD_STORE' 計入CASH
 					SUM(CASE WHEN iou.wRollSource IN ('IOU') THEN iou.wAmount ELSE 0 END) AS wAmount_I,
					SUM(CASE WHEN iou.wRollSource IN ('CIO') THEN iou.wAmount ELSE 0 END) AS wAmount_CI,
					SUM(CASE WHEN iou.wRollSource IN ('MTHINT') THEN iou.wAmount ELSE 0 END) AS wAmount_MI
				FROM #sDataSet_TelebetTranDtl cuhrn
				LEFT JOIN eIOUTran iou ON iou.wGuid = cuhrn.wIOUGuid
				WHERE iou.wTranType IN ('SO', 'IO', 'CIO','PO')
				GROUP BY cuhrn.RowID
			)
			UPDATE tmp 
			SET wAmount_S = CASE WHEN tmp.wBPlayRefNo <> '' THEN (ISNULL(ca.wAmount_S,0)) ELSE ROUND(((ISNULL(ca.wAmount_S,0) / (100 - ISNULL(ett.wRatio, 0))) * 100), 0) END,
				wAmount_I = CASE WHEN tmp.wBPlayRefNo <> '' THEN (ISNULL(ca.wAmount_I,0)) ELSE ROUND(((ISNULL(ca.wAmount_I,0) / (100 - ISNULL(ett.wRatio, 0))) * 100), 0) END,
				wAmount_CI = CASE WHEN tmp.wBPlayRefNo <> '' THEN (ISNULL(ca.wAmount_CI,0)) ELSE ROUND(((ISNULL(ca.wAmount_CI,0) / (100 - ISNULL(ett.wRatio, 0))) * 100), 0) END,
				wAmount_MI = CASE WHEN tmp.wBPlayRefNo <> '' THEN (ISNULL(ca.wAmount_MI,0)) ELSE ROUND(((ISNULL(ca.wAmount_MI,0) / (100 - ISNULL(ett.wRatio, 0))) * 100), 0) END,
				wAmount_C = CASE WHEN tmp.wBPlayRefNo <> '' THEN (tmp.wAmount - (ISNULL(ca.wAmount_S,0) + ISNULL(ca.wAmount_I,0) + ISNULL(ca.wAmount_CI,0) + ISNULL(ca.wAmount_MI,0))) 
							ELSE ((((tmp.wAmount * (100 - ISNULL(ett.wRatio, 0)) / 100) - (ISNULL(ca.wAmount_S,0) + ISNULL(ca.wAmount_I,0) + ISNULL(ca.wAmount_CI,0) + ISNULL(ca.wAmount_MI,0))) / (100 - ISNULL(ett.wRatio, 0))) * 100) END
			FROM #sDataSet_TelebetTranDtl tmp
			INNER JOIN dbo.eTelebetTran ett ON tmp.wTelebetTranRid = ett.RowID
			--INNER JOIN cteUpdateHoldRefNo uhr ON uhr.RowID = tmp.RowID
			LEFT JOIN cteAmount ca ON tmp.RowID = ca.RowID
				
			UPDATE ttd
			SET wCompNo = ISNULL(tmp.wCompNo, ttd.wCompNo),
				wCageCodeIn = ISNULL(tmp.wCageCodeIn, ttd.wCageCodeIn),
				wTelebetTranRid = ISNULL(tmp.wTelebetTranRid, ttd.wTelebetTranRid),
				wCurDateTime = ISNULL(tmp.wCurDateTime, ttd.wCurDateTime),
				wType = ISNULL(tmp.wType, ttd.wType),
				wAmount = ISNULL(tmp.wAmount, ttd.wAmount),
				wAmount_C = ISNULL(tmp.wAmount_C, ttd.wAmount_C),
				wAmount_S = ISNULL(tmp.wAmount_S, ttd.wAmount_S),
				wAmount_I = ISNULL(tmp.wAmount_I, ttd.wAmount_I),
				wAmount_CI = ISNULL(tmp.wAmount_CI, ttd.wAmount_CI),
				wAmount_MI = ISNULL(tmp.wAmount_MI, ttd.wAmount_MI),
				wSysStatus = ISNULL(tmp.wSysStatus, ttd.wSysStatus),
				wResponseStatus = ISNULL(tmp.wResponseStatus, ttd.wResponseStatus),
				wHoldRefNo = ISNULL(tmp.wHoldRefNo, ttd.wHoldRefNo),
				wBPlayRefNo = ISNULL(tmp.wBPlayRefNo, ttd.wBPlayRefNo),
				wIOUGuid = ISNULL(tmp.wIOUGuid, ttd.wIOUGuid),
				wGuid = ISNULL(tmp.wGuid, ttd.wGuid),
				wUpdBy = ISNULL(tmp.wUpdBy, ttd.wUpdBy),
				wUpdDt = dbo.fnUTC8Now(),
				wAgentTotCustCurTableBal_HKD = ISNULL(tmp.wAgentTotCustCurTableBal_HKD, ttd.wAgentTotCustCurTableBal_HKD),
				wAgentTotCustCurTableBal_CNY = ISNULL(tmp.wAgentTotCustCurTableBal_CNY, ttd.wAgentTotCustCurTableBal_CNY),
				wAgentTotCustCurTableBal_PHP = ISNULL(tmp.wAgentTotCustCurTableBal_PHP, ttd.wAgentTotCustCurTableBal_PHP),
				wWithdrawal_Capital = ISNULL(tmp.wWithdrawal_Capital, ttd.wWithdrawal_Capital),
				wWithdrawal_Win = ISNULL(tmp.wWithdrawal_Win, ttd.wWithdrawal_Win),
				wRefRid = ISNULL(tmp.wRefRid, ttd.wRefRid),
				wCustCurTableBal = ISNULL(tmp.wCustCurTableBal, ttd.wCustCurTableBal)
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

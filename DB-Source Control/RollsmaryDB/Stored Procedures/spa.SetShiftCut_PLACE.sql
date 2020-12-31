SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetShiftCut_PLACE] (
	@pCompNo INT,
	@pCageCodeIn VARCHAR(14),
	@pUpdBy BIGINT,
	@pNonceToken VARCHAR(64),
	@pErrCode INT = 0 OUTPUT,
	@pErrMsg NVARCHAR(200) OUTPUT
	)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sBeginTranCount INT = 0
	DECLARE @sUTCTime DATETIME2 = DATEADD(hour, 8, SYSUTCDATETIME())
	DECLARE @sShiftDate DATETIME2 = DATEADD(DAY, DATEDIFF(DAY, 0, @sUTCTime), 0)
	DECLARE @sStartTime DATETIME2
	DECLARE @sUpdBy BIGINT
	DECLARE @sUpdDt DATETIME2
	--Table Row ID
	DECLARE @sPlaceShiftRID BIGINT
	DECLARE @sCustWinLossRID BIGINT
	DECLARE @sLastDateRID BIGINT = 0
	DECLARE @sTableCodeIn VARCHAR(14)
	DECLARE @sXMLStr NVARCHAR(MAX)
	DECLARE @sLoopStart INT = 1
	DECLARE @pRtnRowID		BIGINT

	BEGIN TRY
		-->>>>for result set
		--SELECT @sShiftDate AS wShiftDate
		--RETURN;
		--<<<<
		SET @sBeginTranCount = @@trancount;

		IF @sBeginTranCount = 0
		BEGIN
			BEGIN TRAN
		END

		EXEC spa.GetRowID @pCompNo,
			'ePlaceShift',
			@sPlaceShiftRID OUTPUT;

		SELECT TOP 1 @sLastDateRID = eps.RowID
		FROM dbo.ePlaceShift eps
		WHERE eps.wCompNo = @pCompNo
			AND eps.wCageCodeIn = @pCageCodeIn
			AND eps.wComplete = 0
		ORDER BY eps.RowID DESC

		IF @sLastDateRID > 0
		BEGIN
			UPDATE dbo.ePlaceShift
			SET wComplete = 1 -- smallint
			WHERE RowID = @sLastDateRID

			SELECT TOP 1 @sShiftDate = DATEADD(day, 1, eps.wDate)
			FROM dbo.ePlaceShift eps
			WHERE eps.RowID = @sLastDateRID
		END
		ELSE
		BEGIN
			SELECT TOP 1 @sShiftDate = ISNULL(ecs.wDate, DATEADD(hour, 8, SYSUTCDATETIME()))
			FROM dbo.eCompShift ecs
			WHERE ecs.wCageCodeIn = @pCageCodeIn
				AND ecs.wComplete = 0
				AND ecs.wLineGrp = ''
		END
		--INSERT INTO dbo.ePlaceShift (
		--	RowID,
		--	wCompNo,
		--	wCageCodeIn,
		--	wDate,
		--	wEndDateTime,
		--	wComplete,
		--	wUpdBy,
		--	wUpdDt
		--	)
		--VALUES (
		--	@sPlaceShiftRID, -- RowID - bigint
		--	@pCompNo, -- wCompNo - int
		--	@pCageCodeIn, -- wCageCodeIn - varchar
		--	@sShiftDate, -- wDate - date
		--	@sUTCTime, -- wEndDateTime - datetime2
		--	0, -- wComplete - smallint
		--	@pUpdBy, -- wUpdBy - bigint
		--	@sUTCTime -- wUpdDt - datetime2
		--	)
		SET @sXMLStr = (
				SELECT @sPlaceShiftRID AS RowID, -- RowID - bigint
					@pCompNo AS wCompNo, -- wCompNo - int
					@pCageCodeIn AS wCageCodeIn, -- wCageCodeIn - varchar
					@sShiftDate AS wDate, -- wDate - date
					@sUTCTime AS wEndDateTime, -- wEndDateTime - datetime2
					0 AS wComplete, -- wComplete - smallint
					@pUpdBy AS wUpdBy, -- wUpdBy - bigint
					@sUTCTime AS wUpdDt -- wUpdDt - datetime2
				FOR XML RAW('Record'),
					ROOT('DataSet')
				)

		IF ISNULL(@sXMLStr, '') <> ''
		BEGIN
			EXEC spa.SetPlaceShift @sXMLStr,
				'I',
				@pCompNo,
				@pNonceToken,
				@pErrCode OUTPUT,
				@pErrMsg OUTPUT
		END;
				
		SELECT IDENTITY(INT) AS TmpID,
			ecwlt.RowID AS RowID,
			ecwlt.RowID AS NewRowID, -- will replaced by new generated one
			ecwlt.wTableCodeIn AS wTableCodeIn,
			ecwlt.wStartTime AS wStartTime,
			ert.wAgentCodeIn AS wAgentCodeIn,
			ecwlt.wCustName AS wCustName,
			ecwlt.wUpdBy AS wUpdBy,
			ecwlt.wUpdDt AS wUpdDt
		INTO #sCustWinLossRID
		FROM dbo.eCustWinLossTran ecwlt
		INNER JOIN dbo.eRollTran ert WITH (nolock)
			ON ecwlt.wRollTranNo = ert.wTranNo
		WHERE ecwlt.wStatus = 'O'
			AND ecwlt.wCageCodeIn = @pCageCodeIn

		WHILE (
				@sLoopStart <= (
					SELECT COUNT(*)
					FROM #sCustWinLossRID
					)
				)
		BEGIN
			EXEC spa.GetRowID @pCompNo,
				'eCustWinLossTran',
				@sCustWinLossRID OUTPUT

			UPDATE dbo.#sCustWinLossRID
			SET NewRowID = @sCustWinLossRID
			WHERE TmpID = @sLoopStart

			SET @sLoopStart = @sLoopStart + 1
		END

		--SELECT @sTableCodeIn = ecwlt.wTableCodeIn,
		--	@sCustName = wCustName,
		--	@sStartTime = wStartTime,
		--	@sUpdBy = wUpdBy,
		--	@sUpdDt = wUpdDt
		--FROM dbo.eCustWinLossTran ecwlt
		--WHERE RowID = (
		--		SELECT RowID
		--		FROM dbo.#sCustWinLossRID scwlr
		--		WHERE scwlr.TmpID = @sLoopStart
		--		)
		UPDATE ecwlt
		SET ecwlt.wEndTime = @sUTCTime, -- datetime2			   
			ecwlt.wRealEndTime = NULL, -- datetime2
			ecwlt.wStatus = 'C' -- char
		FROM dbo.eCustWinLossTran AS ecwlt
		INNER JOIN dbo.#sCustWinLossRID scwlr
			ON ecwlt.RowID = scwlr.RowID

		SET @sXMLStr = (
				SELECT *
				FROM (
					SELECT scwlr.NewRowID AS RowID, -- bigint
						ecwlt.wCompNo AS wCompNo, -- int
						ecwlt.wCageCodeIn AS wCageCodeIn, -- varchar
						ecwlt.wRollTranNo AS wRollTranNo, -- varchar
						@sShiftDate AS wDate, -- date
						ecwlt.wCustName AS wCustName, -- nvarchar
						'<' + ecwlt.wCapitalRemark + '>' AS wCapitalRemark, -- nvarchar
						ecwlt.wLeaveRemark AS wLeaveRemark, -- nvarchar
						ecwlt.wCustRemark AS wCustRemark, -- nvarchar
						ecwlt.wLikeRemark AS wLikeRemark, -- nvarchar
						DATEADD(mi, 1, @sUTCTime) AS wStartTime, -- datetime2
						NULL AS wEndTime, -- datetime2
						ecwlt.wWinLoss AS wWinLoss, -- numeric
						ecwlt.wTableCodeIn AS wTableCodeIn, -- varchar
						ecwlt.wRealStartTime AS wRealStartTime, -- datetime2
						ecwlt.wRealEndTime AS wRealEndTime, -- datetime2
						'O' AS wStatus, -- char
						ecwlt.wRemark AS wRemark, -- nvarchar
						ecwlt.wUpdBy AS wUpdBy, -- bigint
						@sUTCTime AS wUpdDt, -- datetime2
						ecwlt.wCapitalAmt AS wCapitalAmt, -- numeric
						ecwlt.wCustomerRid AS wCustomerRid, -- bigint
						ecwlt.wRollingAmt AS wRollingAmt, -- numeric
						ISNULL(ecwlt.wBatchNo, cast(ecwlt.RowID AS VARCHAR(14))) AS wBatchNo, -- varchar
						ISNULL(ecwlt.wCurrCode, 'HKD') AS wCurrCode, -- char
						ecwlt.wFxRate AS wFxRate, -- numeric
						ecwlt.wOperateType AS wOperateType, -- varchar
						ecwlt.wPlayType AS wPlayType, -- varchar
						ecwlt.wRouteUsrID AS wRouteUsrID, -- varchar
						ecwlt.wRouteSessionID AS wRouteSessionID, -- varchar
						ecwlt.wAgentType AS wAgentType, -- varchar
						CASE WHEN ISNULL(ecwlt.wRelateCustWLTranRID,0) = 0 THEN ecwlt.RowID ELSE ecwlt.wRelateCustWLTranRID END AS wRelateCustWLTranRID,
						ecwlt.wPotentialSMS AS wPotentialSMS,
						ecwlt.wIsShareGame AS wIsShareGame,
						ecwlt.wIsGambleTableUp AS wIsGambleTableUp,
						ecwlt.wSMSRemark AS wSMSRemark,
						ecwlt.wShowSMSRemark AS wShowSMSRemark,
						ecwld.wSeatID,
						ecwldd.wWinLoss AS wIpadWinLoss,
						ecwldd.wStatus AS wIpadStatus,
						ecwldd.wEndTime AS wIpadEndTime,
						ecwldd.wRemark AS wIpadRemark,
						'<' + ecwldd.wCapitalRemark_IPad + '>' AS wIpadCapitalRemark,
						ecwldd.wLeaveRemark_IPad AS wIpadLeaveRemark,
						ecwlt.wMDAgentType,
						ecwlt.wOpenSMSStatus,
						ecwlt.wAgentCodeIn,
						wAgentStaffName = ISNULL(ecwlt.wAgentStaffName, ''),
						ecwlt.wAdmissionID
					FROM dbo.eCustWinLossTran AS ecwlt
					INNER JOIN #sCustWinLossRID AS scwlr
						ON ecwlt.RowID = scwlr.RowID
					LEFT JOIN dbo.eCustWinLossDtl ecwld
						ON ecwld.wCustWinLossTranRID = ecwlt.RowID
				     LEFT JOIN dbo.eCustWinLossDtl_Draft AS ecwldd
						 ON ecwldd.wCustWinLossTranRID = ecwlt.RowID
					) AS tempXML
				FOR XML RAW('Record'),
					ROOT('DataSet')
				)

		EXEC spa.SetCustWinLossTran @sXMLStr,
			'I',
			@pCompNo,
			@pNonceToken,
			@pErrCode OUTPUT,
			@pErrMsg OUTPUT

		SET @sXMLStr = (
				SELECT *
				FROM (
					SELECT
						--0, -- RowID - bigint
						scwlr.NewRowID AS wCustWinLossTranRID, -- wCustWinLossTranRID - bigint
						ecwlr.wRemarkType AS wRemarkType, -- wRemarkType - varchar
						ecwlr.wAction AS wAction, -- wAction - varchar
						ecwlr.wAmt AS wAmt, -- wAmt - numeric
						ecwlr.wAmtType AS wAmtType, -- wAmtType - varchar
						ecwlr.wSeqNo AS wSeqNo, -- wSeqNo - smallint
						@sUTCTime AS wUpdDt, -- wUpdDt - datetime2
						ISNULL(ecwlr.wDate, convert(DATE, @sShiftDate)) AS wDate, -- wDate - date
						ecwlr.wIsAddCapital AS wIsAddCapital, -- wIsAddCapital - char
						'I' AS RecordState,
						ecwlr.wInputType
					FROM dbo.eCustWinLossRemark AS ecwlr
					INNER JOIN dbo.#sCustWinLossRID AS scwlr
						ON ecwlr.wCustWinLossTranRID = scwlr.RowID
					) AS tempXML
				FOR XML RAW('Record'),
					ROOT('DataSet')
				)

		IF ISNULL(@sXMLStr, '') <> ''
		BEGIN
			EXEC spa.SetCustWinLossRemark @sXMLStr,
				@pCompNo,
				@pNonceToken,
				@pErrCode OUTPUT,
				@pErrMsg OUTPUT
		END
		
		/*Switch Shift update Follow Staff*/
		DECLARE @sFollowStaffXMLStr xml
		SET @sFollowStaffXMLStr = (
				SELECT *
				FROM (
					SELECT ecwls.RowID AS RowID,
					scwlr.NewRowID AS wCustWinLossTranRID,
					ecwls.wOperateTranDtlRID,
					ecwls.wFollowBy,
					ecwls.wStartDt,
					ecwls.wEndDt,
					ecwls.wStatus as wStatus,
					ecwls.wUpdDt,
					ecwls.wAuthBy
					FROM dbo.eCustWinLossStaff ecwls
					INNER JOIN #sCustWinLossRID scwlr
						ON ecwls.wCustWinLossTranRID = scwlr.RowID AND ecwls.wStatus in ('O','P')
					) AS tempXML
				FOR XML RAW('Record'),
					ROOT('DataSet')
				)

		EXEC spa.SetCustWinLossStaff @sFollowStaffXMLStr,
			'U',
			@pCompNo,
			@pNonceToken,
			@pRtnRowID OUTPUT,			
			@pErrCode OUTPUT,
			@pErrMsg OUTPUT

		--SELECT @sAgentCodeIn = wAgentCodeIn
		--FROM dbo.eRollTran ert
		--INNER JOIN dbo.eCustWinLossTran ecwlt
		--	ON ert.wTranNo = ecwlt.wRollTranNo
		UPDATE ett
		SET --wInDateTime = @sStartTime, -- datetime2								    
			ett.wStatus = 'C', -- char
			ett.wUpdBy = ISNULL(scwlr.wUpdBy, 0), -- bigint
			ett.wUpdDt = ISNULL(scwlr.wUpdDt, @sUTCTime) -- datetime2	
		FROM dbo.eTableTran ett
		INNER JOIN dbo.#sCustWinLossRID scwlr
			ON ett.wTableCodeIn = scwlr.wTableCodeIn
				AND ett.wStatus = 'O'
				AND ett.wAgentCodeIn = scwlr.wAgentCodeIn
				AND ett.wCustName = scwlr.wCustName

		--CLOSE vCursor
		--DEALLOCATE vCursor
		IF @sBeginTranCount = 0
			AND @@trancount > 0
		BEGIN
			COMMIT
		END

		SELECT @sShiftDate AS wShiftDate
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
		EXEC spa.WriteErrorLog @pCompNo,
			@pCageCodeIn,
			@sProcedureName,
			@pErrMsg,
			@sRtnCodeLog OUTPUT,
			@sErrMessageLog OUTPUT
	END CATCH

	IF object_id('tempdb..#sCustWinLossRID') IS NOT NULL
		DROP TABLE #sCustWinLossRID
END
GO

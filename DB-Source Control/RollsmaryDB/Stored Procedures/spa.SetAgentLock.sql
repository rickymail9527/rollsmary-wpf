SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

/****112- eAgentLock ****/
CREATE PROCEDURE [spa].[SetAgentLock] (

	/*
		Base
	*/

	@pXML XML
	,@pActionType CHAR(1)
	,-- I/U/D
	@pMainCompNo INT
	,@pNonceToken VARCHAR(64)
	,@pErrCode INT = 0 OUTPUT
	,@pErrMsg NVARCHAR(200) OUTPUT
	)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sThisTableName VARCHAR(50) = 'eAgentLock'
		,-- For RowID
		@sBeginTranCount INT = 0
		,@sRecCount INT = 0
		,@sRuningIndex INT = 1
		,@sRowID BIGINT = 0
		,@sDocHandle INT
	DECLARE @sReturnRowID TABLE (RowID BIGINT, wAgentCodeIn VARCHAR(18), wAgentCode_Display NVARCHAR(30))

	--select * from @sReturnRowID

	SET @sBeginTranCount = @@trancount;

	SELECT @pErrCode = 0
		,@pErrMsg = '';

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT
		,@pXML

	--  eAgentLock
	SELECT wRowNum = ROW_NUMBER() OVER (
			ORDER BY wCurDateTime
			)
		,*
	INTO #sDataSet
	FROM OPENXML(@sDocHandle, 'DataSet/Record', 1) WITH (
			RowID BIGINT
			,wCompNo INT
			,wCageCodeIn VARCHAR(14)
			,wCurDateTime DATETIME2(7)
			,wAgentCodeIn VARCHAR(14)
			,wActionCode VARCHAR(30)
			,wToken CHAR(36)
			,wExt INT
			,wFailCnt INT
			,wStatus CHAR(1)
			,wReqLock BIT
			,wUpdBy BIGINT
			,wUpdDt DATETIME2(7)
			,wHasIVR BIT
			,wIVRInputPwd VARCHAR(64)
			,wIVRAgentCodeIn VARCHAR(14)
			,wMacAddr VARCHAR(50)
			,wExpireDateTime DATETIME2(7)
			,wAuthID BIGINT
			,wRemark NVARCHAR(100)
			,wMachineName NVARCHAR(100)
			,wFinalAuthID BIGINT
			)

	-- better don't put everything within try, for example
	-- getting mSysTable value
	-- getting currency, period, mCompany ...
	--IF CURRENT_USER IN ('RollsMaryUserReadOnly', 'RollexUserReadOnly') BEGIN
	--	SELECT RowID
	--		,wAgentCodeIn
	--		,wAgentCode_Display
	--	FROM #sDataSet
	--END 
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

			--SELECT @sRecCount = COUNT(*)
			--FROM #sDataSet

			--WHILE @sRuningIndex <= @sRecCount
			--BEGIN
			--	EXEC spa.GetRowId @pMainCompNo
			--		,@sThisTableName
			--		,@sRowID OUTPUT

			--	UPDATE #sDataSet
			--	SET RowID = @sRowID
			--	WHERE wRowNum = @sRuningIndex

			--	SET @sRuningIndex = @sRuningIndex + 1;
			--END

			-- MAIN Logic here, example here is inserting dataset to eAgentLock
			INSERT INTO [dbo].[eAgentLock] (
				wCompNo
				,wCageCodeIn
				,wCurDateTime
				,wAgentCodeIn
				,wActionCode
				,wToken
				,wExt
				,wFailCnt
				,wStatus
				,wReqLock
				,wUpdBy
				,wUpdDt
				,wHasIVR
				,wIVRInputPwd
				,wIVRAgentCodeIn
				,wMacAddr
				,wExpireDateTime
				,wAuthID
				,wRemark
				,wMachineName
				)
			SELECT
				-- Can use dbo.fnGetAllFieldNameInTable('eAgentLock','','N','N','N','') to get below string
				wCompNo
				,wCageCodeIn
				,dbo.fnUTC8Now() AS wCurDateTime
				,wAgentCodeIn
				,wActionCode
				,wToken
				,wExt
				,wFailCnt
				,wStatus
				,wReqLock
				,wUpdBy
				,dbo.fnUTC8Now() AS wUpdDt
				,wHasIVR
				,wIVRInputPwd
				,wIVRAgentCodeIn
				,wMacAddr
				,wExpireDateTime
				,wAuthID
				,wRemark
				,wMachineName
			FROM #sDataSet

			UPDATE #sDataSet SET RowID = SCOPE_IDENTITY()

		END
		ELSE IF @pActionType = 'U'
		BEGIN
			-- Comment field(s) not allow to update
			-- For exmaple Here, wCashChip & wNNChip is not allowed to update
			UPDATE ct
			SET
				-- Can use dbo.fnGetAllFieldNameInTable('eAgentLock','','N','N','Y','tmp') to get below string
				wCompNo = tmp.wCompNo
				,wCageCodeIn = tmp.wCageCodeIn
				,wAgentCodeIn = tmp.wAgentCodeIn
				,wActionCode = tmp.wActionCode
				,wToken = tmp.wToken
				,wExt = tmp.wExt
				,wFailCnt = tmp.wFailCnt
				,wStatus = tmp.wStatus
				,wReqLock = tmp.wReqLock
				,wUpdBy = tmp.wUpdBy
				,wUpdDt = dbo.fnUTC8Now()
				,wHasIVR = tmp.wHasIVR
				,wIVRInputPwd = tmp.wIVRInputPwd
				,wIVRAgentCodeIn = tmp.wIVRAgentCodeIn
				,wMacAddr = tmp.wMacAddr
				,wExpireDateTime = tmp.wExpireDateTime
				,wAuthID = tmp.wAuthID
				,wRemark = tmp.wRemark
				,wMachineName = tmp.wMachineName
				,wFinalAuthID = tmp.wFinalAuthID
			FROM [dbo].[eAgentLock] ct
			INNER JOIN #sDataSet tmp
				ON ct.RowID = tmp.RowID
		END
		ELSE IF @pActionType = 'D'
		BEGIN
			--DELETE [dbo].[eAgentLock] WHERE RowID IN (SELECT RowID FROM #sDataSet);
			-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
			SET @pErrCode = 1;

			RAISERROR (
					'Deleted operation is not allowed'
					,16
					,1
					);
		END

		-- Return RowID affected
		SELECT RowID = ds.RowID
		,wAgentCodeIn = ds.wAgentCodeIn
		,wAgentCode_Display = ma.wAgentCode_Display
		FROM #sDataSet ds
		INNER JOIN dbo.mAgent ma
		ON ma.wAgentCodeIn = ds.wAgentCodeIn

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

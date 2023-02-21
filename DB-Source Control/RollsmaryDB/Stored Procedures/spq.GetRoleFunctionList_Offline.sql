SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
Create PROCEDURE [spq].[GetRoleFunctionList_Offline] (
	@pUsrId AS VARCHAR(15)
	,@pMsg AS NVARCHAR(100) OUTPUT
	)
AS
BEGIN TRY
	SET NOCOUNT ON;

	DECLARE @dRoleRid	AS bigint,
			@dRoleCd	AS varchar(15);

	SET @pUsrId = ISNULL(@pUsrId,'');
	SELECT @dRoleCd = wRoleCd FROM [dbo].[mUsr] WHERE wUsrId = @pUsrId AND wStatus = 'ACTIVE';
	--IF @dRoleCd IS NULL
	--	SET	@dRoleCd = 'Administrator';

	SELECT @dRoleRid =  RowID FROM [dbo].[mRole] WHERE wRoleCd = @dRoleCd;

	--WITH cteFunction
	--AS (
	--	SELECT wFunctionCd
	--		,wParentCd
	--		,wNamespace
	--		,wActionType
	--		,wStatus
	--		,wDllName
	--		,wSort
	--		,wChkStaffCard
	--		,wChkActionCode
	--		,wChkAuthStaffCard
	--		,wChkAuthActionCode
	--		,wChkIVR
	--		,wIsKeepLog
	--		,wReqAgentLock
	--	FROM dbo.mFunction_Offline mf
	--	WHERE mf.wStatus = 'A'
	--	)
	SELECT mf.wParentCd
		,mf.wFunctionCd AS wFunctionCd
		,mf.wNamespace AS wNamespace
		,mf.wActionType AS wActionType
		,mf.wDllName AS wDllName
		,mf.wSort AS wSort
		,mf.wChkStaffCard AS wChkStaffCard
		,mf.wChkActionCode AS wChkActionCode
		,mf.wChkAuthStaffCard AS wChkAuthStaffCard
		,mf.wChkAuthActionCode AS wChkAuthActionCode
		,mf.wChkIVR AS wChkIVR
		,mf.wIsKeepLog AS wIsKeepLog
		,mrf.wRoleRid AS wRoleRid
		,mrf.wCompNo AS wCompNo
		,mrf.wCageCodeIn AS wCageCodeIn
		,mrf.wRoleCd AS wRoleCd
		,ISNULL(mrf.wStatus, 'T') AS wStatus
		,mrf.wCrtBy AS wCrtBy
		,mrf.wCrtDt AS wCrtDt
		,mrf.wUpdBy AS wUpdBy
		,mrf.wUpdDt AS wUpdDt
		,mf.wReqAgentLock AS wReqAgentLock
	FROM dbo.mFunction_Offline mf
	LEFT JOIN dbo.mRoleFunction mrf
		ON mf.wFunctionCd = mrf.wFunctionCd
			AND mf.wActionType = mrf.wActionType AND mrf.wRoleRid = @dRoleRid
	LEFT JOIN dbo.mUsr mu
		ON mu.wRoleCd = mrf.wRoleCd
	WHERE mf.wStatus = 'A'
		AND mrf.wStatus = 'A'
		AND (
			mu.wUsrId = @pUsrId
			OR @pUsrId = ''
			)
		AND mu.wStatus = 'ACTIVE'
		--OR mf.wActionType = 'MENU'
	ORDER BY wFunctionCd, wActionType

	SET @pMsg = ''
END TRY

BEGIN CATCH
	SET @pMsg = 'SYSTEM_ERROR';

	-- Raise an error with the details of the exception
	DECLARE @ErrMsg AS NVARCHAR(4000)
		,@ErrSeverity AS INT
		,@dRtnCode AS INT;

	SELECT @ErrMsg = ERROR_MESSAGE()
		,@ErrSeverity = ERROR_SEVERITY();

	EXEC [spa].[WriteErrorLog]
		--(
		@pMainCompNo = NULL
		,@pCompNo = NULL
		,@pLogCode = '[spq].[GetRoleFunctionList_Offline]' -- Name of stored procedure or predined event code
		,@pLogInfo = @ErrMsg -- User define log message
		,@pRtnCode = @dRtnCode OUTPUT
		,@pErrMsg = @ErrMsg OUTPUT;

	--)
	RAISERROR (
			@ErrMsg
			,@ErrSeverity
			,1
			);
END CATCH
GO

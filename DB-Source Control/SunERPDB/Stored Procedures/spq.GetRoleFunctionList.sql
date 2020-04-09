SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRoleFunctionList] (
	@pUsrId AS VARCHAR(15)
	,@pMsg AS NVARCHAR(100) OUTPUT
	)
AS
BEGIN TRY
	SET NOCOUNT ON;

	DECLARE 
	@dRoleRid	AS bigint,
	@dRoleCd	AS varchar(15),
	@sUsrId		AS VARCHAR(15);

	SET @sUsrId = ISNULL(@pUsrId,'');
	SELECT @dRoleCd = wRoleCd FROM RollsMary.[dbo].[mUsr] WHERE wUsrId = @sUsrId AND wStatus = 'ACTIVE';

	SELECT @dRoleRid =  RowID FROM RollsMary.[dbo].[mRole] WHERE wRoleCd = @dRoleCd;


	SELECT mf.wParentCd AS ParentCd 
		,mf.wFunctionCd AS FunctionCd
		,mf.wNamespace AS FuncNamespace -- result col name changed to avoid reserved words 
		,mf.wActionType AS ActionType
		,mf.wDllName AS DllName
		,mf.wSort AS Sort
		,mf.wChkStaffCard AS ChkStaffCard
		,mf.wChkActionCode AS ChkActionCode
		,mf.wChkAuthStaffCard AS ChkAuthStaffCard
		,mf.wChkAuthActionCode AS ChkAuthActionCode
		,mf.wChkIVR AS ChkIVR
		,mf.wIsKeepLog AS IsKeepLog
		,mrf.wRoleRid AS RoleRid
		,mrf.wCompNo AS CompNo
		,mrf.wCageCodeIn AS CageCodeIn
		,mrf.wRoleCd AS RoleCd
		,ISNULL(mrf.wStatus, 'T') AS RoleFuncStatus -- result col name changed to avoid reserved words 
		,mrf.wCrtBy AS CrtBy
		,mrf.wCrtDt AS CrtDt
		,mrf.wUpdBy AS UpdBy
		,mrf.wUpdDt AS UpdDt
		,mf.wReqAgentLock AS ReqAgentLock
	FROM RollsMary.dbo.mFunction mf
	LEFT JOIN RollsMary.dbo.mRoleFunction mrf
		ON mf.wFunctionCd = mrf.wFunctionCd
			AND mf.wActionType = mrf.wActionType AND mrf.wRoleRid = @dRoleRid
	LEFT JOIN RollsMary.dbo.mUsr mu
		ON mu.wRoleCd = mrf.wRoleCd
	WHERE mf.wStatus = 'A'
		AND mrf.wStatus = 'A'
		AND (
			mu.wUsrId = @sUsrId
			OR @sUsrId = ''
			)
		AND mu.wStatus = 'ACTIVE'
	ORDER BY mf.wFunctionCd, mf.wActionType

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

	EXEC RollsMary.[spa].[WriteErrorLog]
		--(
		@pMainCompNo = NULL
		,@pCompNo = NULL
		,@pLogCode = '[spq].[GetRoleFunctionList]' -- Name of stored procedure or predined event code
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

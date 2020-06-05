SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRoleFunctionList_ByType] (
	@pUsrId AS VARCHAR(15)
	,@pType VARCHAR(20)		-- '' = Mary / 'PITPAD' = 場面iPad
	,@pMsg AS NVARCHAR(100) OUTPUT
	)
AS
BEGIN TRY
	SET NOCOUNT ON;

	--DBML
	/*
	DECLARE @rtn TABLE
	(
		wParentCd			VARCHAR(40),
		wFunctionCd			VARCHAR(40),
		wNamespace			VARCHAR(100),
		wActionType			varchar(15),
		wDllName			VARCHAR(30),
		wSort				INT,
		wChkStaffCard		CHAR(1),
		wChkActionCode		CHAR(1),
		wChkAuthStaffCard	CHAR(1),
		wChkAuthActionCode	CHAR(1),
		wChkIVR				CHAR(1),
		wIsKeepLog			CHAR(1),
		wRoleRid			BIGINT,
		wCompNo				INT,
		wCageCodeIn			VARCHAR(14),
		wRoleCd				VARCHAR(15),
		wStatus				CHAR(1),
		wCrtBy				BIGINT,
		wCrtDt				DATETIME2(7),
		wUpdBy				BIGINT,
		wUpdDt				DATETIME2(7),
		wReqAgentLock		CHAR(1)
	)
	SELECT * FROM @rtn r RETURN;
	--*/

	DECLARE @dRoleRid	AS bigint,
			@dRoleCd	AS varchar(15);

	CREATE TABLE #sTmpFunctionLst (
		wParentCd		VARCHAR(40),
		wNamespace		VARCHAR(100)
	)

	SET @pUsrId = ISNULL(@pUsrId,'');
	SELECT @dRoleCd = wRoleCd FROM [dbo].[mUsr] WHERE wUsrId = @pUsrId AND wStatus = 'ACTIVE';
	SELECT @dRoleRid =  RowID FROM [dbo].[mRole] WHERE wRoleCd = @dRoleCd;

	IF @pType = 'PITPAD' BEGIN
		INSERT #sTmpFunctionLst	( wParentCd, wNamespace )  SELECT 'AGENTCRMBAR', '';			-- CRM Right Bar
		INSERT #sTmpFunctionLst	( wParentCd, wNamespace )  SELECT 'PLACEV2', '';				-- 場面V2
		INSERT #sTmpFunctionLst	( wParentCd, wNamespace )  SELECT 'PLACE', '';					-- 場面
		INSERT #sTmpFunctionLst	( wParentCd, wNamespace )  SELECT 'PLACE_ROOT', 'PitPad';		-- PitPad Menu
			
	END 

	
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
	FROM dbo.mFunction mf
	LEFT JOIN dbo.mRoleFunction mrf
		ON mf.wFunctionCd = mrf.wFunctionCd
			AND mf.wActionType = mrf.wActionType AND mrf.wRoleRid = @dRoleRid
	LEFT JOIN dbo.mUsr mu
		ON mu.wRoleCd = mrf.wRoleCd
	LEFT JOIN #sTmpFunctionLst stfl
		ON stfl.wParentCd = mf.wParentCd
	WHERE mf.wStatus = 'A'
		AND mrf.wStatus = 'A'
		AND (
			mu.wUsrId = @pUsrId
			OR @pUsrId = ''
			)
		AND mu.wStatus = 'ACTIVE'
		AND (@pType = '' OR 
			(@pType <> '' 
			AND stfl.wParentCd IS NOT NULL
			AND (stfl.wNamespace = '' OR mf.wNamespace = stfl.wNamespace)
			))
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

IF OBJECT_ID('tempdb..#sTmpFunctionLst') IS NOT NULL
		DROP TABLE #sTmpFunctionLst
GO

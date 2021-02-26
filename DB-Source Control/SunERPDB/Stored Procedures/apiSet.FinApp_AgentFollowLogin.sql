SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiSet].[FinApp_AgentFollowLogin]
/*
	版面: API
	20.3 [Sunpeople] Agent Follow Chat Login
*/
(
    @pRowID   BIGINT,

    @pErrCode INT = 0 OUTPUT,
    @pErrMsg  NVARCHAR(200) OUTPUT
	
	/*
	DECLARE @pErrCode INT,
	        @pErrMsg NVARCHAR(200);
	EXEC [apiSet].[FinApp_AgentFollowLogin]  @pRowID = 10000000019753,  -- bigint
	                                         @pErrCode = @pErrCode OUTPUT, -- int
	                                         @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

	SELECT @pErrCode, @pErrMsg
	*/
)
AS
BEGIN
	SET NOCOUNT ON;
	
	SET @pErrCode = 0
	SET @pErrMsg = ''

	DECLARE @sCName NVARCHAR(30),
		@sDeptCode NVARCHAR(50),
		@sADAccount VARCHAR(40),
		@sDialCode VARCHAR(10),
		@sTel VARCHAR(20),
		@sRoleCd VARCHAR(15)

	SELECT TOP (1)
		@sCName = usr.wCName, 
		@sDeptCode = CASE WHEN mD.wDeptCode_Display = '' THEN md.wCName ELSE md.wDeptCode_Display END,
		@sADAccount = usr.wADAccount,
		@sDialCode = ISNULL(usr.wPrivateTelCountryCode, ''),
		@sTel = ISNULL(usr.wPrivateTel, ''),
		@sRoleCd = usr.wRoleCd
	FROM Rollsmary.dbo.mUsr usr 
	INNER JOIN Rollsmary.dbo.mDepartment md ON usr.wDept = md.wCode AND usr.wLineGrp = md.wUserLineGrp AND md.wActive = 'A' 
	WHERE usr.RowID = @pRowID AND usr.wStatus = 'ACTIVE'
	IF @@ROWCOUNT = 0 BEGIN
		SET @pErrCode = 4005
		SET @pErrMsg = 'ERR_CAGE_NOT_FOUND'
		RETURN
	END

	IF NOT EXISTS (
		SELECT 1  
		FROM RollsMary.dbo.mRole AS mr
		INNER JOIN RollsMary.dbo.mRoleFunction AS mrf ON mr.RowID = mrf.wRoleRid AND mrf.wStatus = 'A'
		INNER JOIN RollsMary.dbo.mFunction AS mf ON mf.wFunctionCd = 'SUNPPL_SUNCHAT' AND mrf.wFunctionCd = mf.wFunctionCd AND mf.wActionType = 'MENU' AND mrf.wActionType = mf.wActionType AND mf.wStatus = 'A'
		WHERE mr.wRoleCd = @sRoleCd
	) BEGIN
		SET @pErrCode = 4012
		SET @pErrMsg = 'ERR_PERMISSION_DENIED'
		RETURN
	END

	SELECT 
		CONVERT(varchar(50), @pRowID) AS wUserCodeIn,
		@sCName AS wCName,
		@sDeptCode AS wDeptCode_Display,
		@sADAccount AS wADAccount,
		@sDialCode AS wDialCode, 
		@sTel AS wTel

END
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- Stored Procedure

CREATE PROCEDURE [apiGet].[RoliPad_GetAgentByCode]
(
	@pStr VARCHAR(40),
	@pIsOnlyAgent CHAR(1),
	@pLoginName NVARCHAR(50)
)
AS
BEGIN
	SET NOCOUNT ON;	
	DECLARE @sMaxCalulatedLevel INT = 9,			
			@sIsNewFormatLineGrp_V VARCHAR(1),
			@sIsJOUser CHAR(1) = 'N',
			@sJOUser NVARCHAR(100),
			@sLoginUserLineGrp NVARCHAR(10)

	SELECT @sIsNewFormatLineGrp_V = s.wValue FROM mSysTable s
	WHERE s.wItemCode = 'CHK_AGENTCODE_V'

	SELECT @sJOUser = mst.wValue FROM dbo.mSysTable mst
	WHERE mst.wItemCode = 'JO_USER'

	SELECT @sLoginUserLineGrp = mu.wLineGrp FROM dbo.mUsr mu
	WHERE mu.wUsrId = @pLoginName
	AND mu.wStatus = 'ACTIVE'

	IF (ISNULL(@sJOUser, '') = @pLoginName) BEGIN
		SET @sIsJOUser = 'Y'
	END
	
	
	SELECT 
		ma.RowID AS wUsrRid,
		ma.wAgentCode,
		ma.wAgentCode_Old,
		ma.wAgentCode_Src,
		ma.wAgentNo,
		ma.wCName,
		ma.wEName,
		ma.wGroupNo,
		ma.wShareGrp,
		ma.wCompNo,
		ma.wUpLvlAgentCodeIn,
		ma.wAgentCode_Display,
		ma.wTel,
		ma.wAgentCodeIn,
		ma.wAuthIdentity,
		ma.wType,
		ma.wNickName,
		ma.wNationality,
		ma.wAddress,
		ma.wTel,
		ma.wLineGrp,
		ma.wAgentLevel + 1 AS wAgentLevel,
		@sIsNewFormatLineGrp_V AS wIsNewFormatLineGrp_V,
		CASE WHEN (ma.wAgentLevel + 1 - ISNULL(ma.wShareLevel, 1)) <= @sMaxCalulatedLevel THEN 'N' ELSE 'Y' END AS wErrExceedMaxAgentLevel
	FROM dbo.mAgent ma
	WHERE 
		ma.wStatus = 'A'
		AND (ma.wType = 'AGENT' OR @pIsOnlyAgent = 'N')
		AND (
			ma.wAgentCode = @pStr 
			OR ma.wAgentCode_Src = @pStr 
			OR ma.wAgentCode_Old = @pStr)
		AND (
			@sLoginUserLineGrp = ''
			OR (ma.wLineGrp = @sLoginUserLineGrp OR ma.wShareGrp = @sLoginUserLineGrp))
		AND (ma.wShareGrp = 'JO' OR @sIsJOUser = 'N')

	
END
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SCM_GetAgentByAgentCode_Old]
(
/*
	版面: API
*/
	@pAgentCode_Old		VARCHAR(14),
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;

	SET @pErrCode = 0
	SET @pErrMsg = ''
	DECLARE @cnt INT = 0

	DECLARE @vRtn TABLE (
		AgentCodeIn VARCHAR(14),
		AgentCode_Old NVARCHAR(20),
		AgentName NVARCHAR(50),
		Nationality VARCHAR(3)
	)

	SELECT @cnt = COUNT(1)
	FROM RollsMary.dbo.mAgent ma
	WHERE (ma.wAgentCode_Old = @pAgentCode_Old OR ma.wAgentCode = @pAgentCode_Old)
		AND ma.wType = 'AGENT'
		AND ma.wStatus = 'A'
	
	IF (@cnt = 1)
	BEGIN
		INSERT INTO @vRtn (
			AgentCodeIn,
			AgentCode_Old,
			AgentName,
			Nationality
			)
		SELECT ma.wAgentCodeIn,
			IIF(ma.wAgentCode_Old = '', ma.wAgentCode, ma.wAgentCode_Old),
			ma.wCName,
			ISNULL(ma.wNationality, '')
		FROM RollsMary.dbo.mAgent ma
		WHERE (
				ma.wAgentCode_Old = @pAgentCode_Old
				OR ma.wAgentCode = @pAgentCode_Old
				)
			AND ma.wType = 'AGENT'
			AND ma.wStatus = 'A'
	END
	ELSE BEGIN 
	        SET @pErrCode = 4004
			SET @pErrMsg = 'ERR_AGENT_NOT_FOUND'
	END

	SELECT vr.AgentCodeIn,
           vr.AgentCode_Old,
           vr.AgentName,
           vr.Nationality 
	FROM @vRtn vr
END
GO

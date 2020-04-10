SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiSet].[SCM_SetAgentLoginPw] (
    @pAgentCodeIn   VARCHAR(14),
    @pOldWebPassword	VARCHAR(64),
    @pNewWebPassword	VARCHAR(64), 
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
	)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @cnt int;
	DECLARE @sOldPassword VARCHAR(64);
	DECLARE @sXMLmAgent NVARCHAR(MAX) = ''

	DECLARE @sReturnRowID TABLE (
    	RowID		BIGINT
    )
    
    --For VS DBML/EDMX
    --SELECT * FROM @sReturnRowID; RETURN;

	SELECT @cnt = COUNT(1)
	FROM RollsMary.dbo.mAgent ma
	WHERE ma.wAgentCodeIn = @pAgentCodeIn
		AND ma.wType = 'AGENT'
		AND ma.wStatus = 'A'
	
	IF (@cnt = 1)
	BEGIN
		SELECT @sOldPassword = ma.wWebPassword
		FROM RollsMary.dbo.mAgent ma
		WHERE ma.wAgentCodeIn = @pAgentCodeIn
			AND ma.wType = 'AGENT'
			AND ma.wStatus = 'A'

		IF (@sOldPassword = @pOldWebPassword)
		BEGIN
			UPDATE ma
			SET ma.wWebPassword = @pNewWebPassword, ma.wIsSysTelbPw = 'N'
			FROM RollsMary.dbo.mAgent ma
			WHERE ma.wAgentCodeIn = @pAgentCodeIn
				AND ma.wType = 'AGENT'
				AND ma.wStatus = 'A'
		END
		ELSE
		BEGIN
			SET @pErrCode = 4006
			SET @pErrMsg = 'ERR_PASSWORD_MISMATCH'
		END
	END
	ELSE BEGIN 
	        SET @pErrCode = 4004
			SET @pErrMsg = 'ERR_AGENT_NOT_FOUND'
	END
		
END
GO

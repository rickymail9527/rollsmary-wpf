SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiSet].[Telb_SetAgentPassword] (
    @pAgentCodeIn   VARCHAR(14),
    @pOldWebPassword	VARCHAR(64),
    @pNewWebPassword	VARCHAR(64), 
    @pResultCode		VARCHAR(10) OUTPUT,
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
	FROM dbo.mAgent ma
	WHERE ma.wAgentCodeIn = @pAgentCodeIn
		AND ma.wType = 'AGENT'
		AND ma.wStatus = 'A'
	
	IF (@cnt = 1)
	BEGIN
		SELECT @sOldPassword = ma.wWebPassword
		FROM dbo.mAgent ma
		WHERE ma.wAgentCodeIn = @pAgentCodeIn
			AND ma.wType = 'AGENT'
			AND ma.wStatus = 'A'

		IF (@sOldPassword = @pOldWebPassword)
		BEGIN
			UPDATE ma
			SET ma.wWebPassword = @pNewWebPassword, ma.wIsSysTelbPw = 'N'
			FROM dbo.mAgent ma
			WHERE ma.wAgentCodeIn = @pAgentCodeIn
				AND ma.wType = 'AGENT'
				AND ma.wStatus = 'A'
				
			SET @pResultCode = '0001'
		END
		ELSE
		BEGIN
			SET @pResultCode = '5003'
			SET @pErrMsg = 'ERR_PASSWORD_MISMATCH'
		END
	END

	IF OBJECT_ID('tempdb..#sTmpAgent') IS NOT NULL
		DROP TABLE #sTmpAgent
		
END
GO

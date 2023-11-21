SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[Finance_GetFinanceAppsAccountInfoSetting]
(
/*
	Finance App [BO]
	15.12 Get Account Info Setting [BO] 獲取戶口查數易賬戶記錄

	EXEC [apiGet].[Finance_GetFinanceAppsAccountInfoSetting] '1000010857'
*/

	@pAgentCodeIn VARCHAR(14),

    @pErrCode     INT = 0 OUTPUT ,
    @pErrMsg      NVARCHAR(200) = '' OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sTrue  bit = 1
	DECLARE @sFalse bit = 0

	IF NOT EXISTS (SELECT 1 FROM Rollsmary.dbo.mAgent ma WHERE ma.wAgentCodeIn = @pAgentCodeIn AND ma.wAgentLevel >= 3) BEGIN
		SET @pErrCode = 4004;
		SET @pErrMsg = 'ERR_AGENT_NOT_FOUND';
		RAISERROR(@pErrMsg, 16, 1);
	END

	DECLARE @sFullActionType TABLE
	(
		ActionType VARCHAR(20)
	)

	INSERT INTO @sFullActionType
	(
	    ActionType
	)
	SELECT ActionTypes.value
	FROM string_split('APPS_LOGIN,APPS_TRANSFER,RESET_LOGIN_PW,PW_AUTH,RESET_TRAN_PW', ',') AS ActionTypes

	DECLARE @sActionTypes NVARCHAR(100) = '[]'
	SELECT TOP (1) 
		@sActionTypes = ActionTypes 
	FROM [SUNERP].[dbo].[FinanceAppsAccountInfoSetting]
	WHERE AgentCodeIn = @pAgentCodeIn

	SELECT 
		fat.ActionType,
		(CASE WHEN s.value IS NULL THEN @sFalse ELSE @sTrue END) AS IsActive
	FROM @sFullActionType fat
	LEFT JOIN (SELECT value FROM OPENJSON(@sActionTypes)) s ON fat.ActionType = s.value
		
END
GO

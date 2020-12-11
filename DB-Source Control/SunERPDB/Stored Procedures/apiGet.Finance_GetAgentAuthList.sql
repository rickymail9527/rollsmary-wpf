SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[Finance_GetAgentAuthList]
(
	/*
	   Finance App
	   12.1 Get Agent Auth List  授權人-獲取授權人列表

	   EXEC [apiGet].[Finance_GetAgentAuthList]  '1000010180'
	*/

	@pAgentCodeIn VARCHAR(14)
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	SELECT ma.wAgentCode, ma.wAgentCode_Display, ma.wAgentCodeIn, ma.wCName, ma.wNickName, ma.wTel
	FROM RollsMary.dbo.mAgent ma
	WHERE ma.wType = 'AUTH'
	AND ma.wStatus = 'A'
	AND ma.wUpLvlAgentCodeIn = @pAgentCodeIn
	
END

GO

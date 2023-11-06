SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[Supreme_GetAgentListBySearch_ForAddTel]
(						  
	@pAgentCode NVARCHAR(30),
	@pDialCode VARCHAR(14),
	@pTel VARCHAR(14)
)
AS
BEGIN
	SET NOCOUNT ON;

	SET @pAgentCode = ISNULL(@pAgentCode, '')
	--SET @pAgentCodeIn= ISNULL(@pAgentCodeIn, '')
	SET @pDialCode= ISNULL(@pDialCode, '')
	SET @pTel = ISNULL(@pTel, '')

	DECLARE 
		@sRockChatName VARCHAR(100) = ''

	-- Get RockChatName
	SELECT TOP 1 @sRockChatName = UserName FROM SUNERP.dbo.SupremeAgentChatRoomLoginInfo 
	WHERE DialCode = @pDialCode AND Tel = @pTel


	-----------------------------------------------
	-- Get Auth List
	SELECT 
		UpLvlAgentCodeIn = ma.wUpLvlAgentCodeIn,
		DialCode = @pDialCode,
		Tel = @pTel,
		RockChatName = ISNULL(@sRockChatName, ''),
		AgentCodeIn = wAgentCodeIn,
		AgentCode = wAgentCode,
		AgentCode_Old = wAgentCode_Old, 
		AgentCode_Display = ma.wAgentCode_Display, 
		CName = ma.wCName, 
		AuthIdentity = ma.wAuthIdentity,
		TitleName = CONCAT(ISNULL(mlu.wTitle, '') , CASE WHEN mlu.wTitle IS NULL AND ma.wCName IS NULL THEN '' ELSE ' - ' END, ma.wCName )
	FROM RollsMary.dbo.mAgent AS ma
	INNER JOIN RollsMary.dbo.mLookUp AS mlu ON mlu.wCode = ma.wAuthIdentity AND mlu.wType = 'AUTH_IDENT'
	WHERE ma.wStatus = 'A' AND ma.wType = 'AUTH' 
		AND (wAgentCode = @pAgentCode OR wAgentCode_Old = @pAgentCode OR wAgentCode_Display = @pAgentCode)
	ORDER BY wCName


	DROP TABLE IF EXISTS #sResultTable

END
GO

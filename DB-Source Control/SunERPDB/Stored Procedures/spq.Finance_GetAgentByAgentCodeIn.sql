SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[Finance_GetAgentByAgentCodeIn]
(
	/*
		exec [spq].[Finance_GetAgentByAgentCodeIn] '30000000010018' , 0, ''
	*/
    @pAgentCode AS		NVARCHAR(20),
	@pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;	

	SET @pErrCode =0;
	SET @pErrMsg = '';

	IF (SELECT TOP 1 a.wType FROM [RollsMary].[dbo].[mAgent] a WHERE a.wAgentCodeIn = @pAgentCode) = 'AUTH'
	BEGIN
		SET @pAgentCode = (SELECT TOP 1 a.wUpLvlAgentCodeIn FROM [RollsMary].[dbo].[mAgent] a WHERE a.wAgentCodeIn = @pAgentCode)
	END

	SELECT TOP 1 a.RowID,
		a.wCompNo AS CompNo,
		a.wCageCodeIn AS CageCodeIn,
		a.wAgentCode AS AgentCode,
		a.wAgentCodeIn AS AgentCodeIn,
		a.wAgentCode_Src AS AgentCodeSrc,
		a.wAgentCode_Old AS AgentCodeOld,
		a.wAgentCode_Display AS AgentCodeDisplay,
		a.wCName AS CName,
		a.wEName AS EName,
		a.wNickName AS NickName,
		a.wType AS Type,
		a.wAuthIdentity AS AuthIdentity
	FROM [RollsMary].dbo.mAgent a
	WHERE wStatus IN ('A', 'I')
			AND a.wAgentCodeIn = @pAgentCode
		


						
END
GO

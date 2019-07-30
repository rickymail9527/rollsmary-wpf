SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetMAgentByAgentCode] @pAgentCode NVARCHAR(20)
AS
BEGIN
	SET NOCOUNT ON;

	SELECT [RowID],
		[wCompNo],
		[wCageCodeIn],
		[wAgentCode],
		[wSubCode],
		[wAgentCodeIn],
		[wCName],
		[wEName],
		[wAgentCode_Old],
		[wAgentCode_Src],
		[wType],
		[wWebPassword],
		[wTelebetCurrCode],
		[wIsSysTelbPw],
		[wTelbCashType],
		[wNationality]
	FROM [dbo].[mAgent]
	WHERE (
			wAgentCode = @pAgentCode
			OR wAgentCode_Old = @pAgentCode
			)
		AND (wType = 'AGENT')
		AND (wStatus = 'A')
END
GO

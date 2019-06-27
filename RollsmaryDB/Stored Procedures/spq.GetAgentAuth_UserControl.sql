SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
Create PROCEDURE [spq].[GetAgentAuth_UserControl] (
	@pAgentCodeIn VARCHAR(14)
	)
AS
BEGIN
	SET NOCOUNT ON

    SELECT RowID, wAgentCodeIn, wCName AS wAuthCName, wEName AS wAuthEName
	FROM [dbo].[mAgent] 
	Where wType = 'AUTH' 
	AND wStatus = 'A' 
	AND wUpLvlAgentCodeIn = @pAgentCodeIn 

END


GO

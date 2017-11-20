CREATE PROCEDURE [spq].[GetAgent_ForEat]
	@pCardNo		VARCHAR(50)
AS
BEGIN
	SET NOCOUNT ON;
	SELECT m.wAgentCodeIn
	FROM [dbo].[mAgent] AS m
	INNER JOIN [dbo].[mAgentCard] AS mc ON
		m.wAgentCodeIn = mc.wAgentCodeIn
	WHERE m.wStatus = 'A' AND
		  mc.wStatus = 'A' AND
		  mc.wCardNo = @pCardNo
END

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spq].[GetAgentRelation] 
	@pAgentCodeIn VARCHAR(14)
	, @pOtherAgent CHAR(1) = 'N'	-- N = 相關戶口 | Y = 其他戶口
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;


	SELECT ar.*,
	ag.wAgentCode,
	ag.wAgentCode_Display,
	ag.wCName
	FROM eAgentRelation ar
	INNER JOIN dbo.mAgent ag ON
	ar.wRelateAgentCodeIn = ag.wAgentCodeIn  
	WHERE
		ar.wAgentCodeIn = @pAgentCodeIn
	AND
		ar.wStatus = 'A'  
	AND 
		ag.wStatus != 'T'
	AND
		((@pOtherAgent = 'N' AND ar.wRelation = 'AGENT')
		OR
		(@pOtherAgent = 'Y' AND ar.wRelation != 'AGENT'))   


END
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentTree]
(
	-- exec [spq].[GetAgentTree] '1000048718', 'N'
	@pAgentCodeIn			VARCHAR(14),
    @pShowSelf				CHAR = 'N'
)
AS
BEGIN
	SET NOCOUNT ON;
    DECLARE @sAgentCodeIn varchar(14) = @pAgentCodeIn
	DECLARE @sShowSelf char = @pShowSelf
	

	/* CREATE TABLE @resultTable(
		AgentCodeIn varchar(14), 
		AgentLevel int, -- 1 - highest lvl 
		AgentCode nvarchar(20), 
		AgentCode_Old nvarchar(20), non-lowest level  use 
		AgentCode_Src nvarchar(20), 
		CName nvarchar(50), 
		AgentCode_Display nvarchar(30)

	)*/

	/*
		Remarks:
		non-lowest level use AgentCode_Old
		lowest level use AgentCode_Display
		example: 

		A				 > AA					 > (AA) 001組 6688			>  謝安尼 (安尼姐)
		AgentCode_Old		AgentCode_Old			AgentCode_Display			CName
	*/

    SELECT
    	isnull(a.wAgentCodeIn, '') AS AgentCodeIn, 
		isnull(a.wAgentLevel, '') AS AgentLevel, 
		isnull(a.wAgentCode, '') AS AgentCode,
		isnull(a.wAgentCode_Old, '') AS AgentCode_Old, 
		isnull(a.wAgentCode_Src, '') AS AgentCode_Src, 
		isnull(a.wCName, '') AS CName, 
		isnull(a.wAgentCode_Display, '') AS AgentCode_Display
    FROM
    	RollsMary.dbo.mAgentLevel al
    INNER JOIN
    	RollsMary.dbo.mAgent a ON al.wLvlAgentCodeIn = a.wAgentCodeIn
    WHERE
    	al.wAgentCodeIn = @sAgentCodeIn
    AND
    	al.wExpireYearMth = ''
    AND
    	(@sShowSelf = 'Y' OR al.wAgentCodeIn != al.wLvlAgentCodeIn)
    ORDER BY
    	a.wAgentLevel
END


GO

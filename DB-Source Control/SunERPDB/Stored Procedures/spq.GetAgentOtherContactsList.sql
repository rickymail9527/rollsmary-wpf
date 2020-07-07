SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spq].[GetAgentOtherContactsList]
(   
	  @pAgentCodeIn VARCHAR(14)
)
AS
BEGIN
SET NOCOUNT ON

	SELECT
		aoc.RowID,
		FullName,
		DialCode,
		Tel,
		CountryCode,
		ISNULL(lui.RecCode, Relation) AS Relation
	FROM
		[dbo].[AgentOtherContacts] aoc
	LEFT JOIN
		[dbo].[LookUpItem] lui
	ON
		aoc.Relation <> '' AND lui.RecType = 'AGENT_OTHER_CONTACT_RELATION' AND aoc.Relation = lui.RecCode AND lui.RecStatus = 'A'
	WHERE
		AgentCodeIn = @pAgentCodeIn
	AND
		aoc.RecStatus = 'A'
	ORDER BY aoc.UpdDt DESC, FullName
END
GO

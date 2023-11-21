SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSAgentFollowDetails]
(
	@pAgentCodeIn   VARCHAR(14)
)
AS
BEGIN
	DECLARE 
		@sLevel3AgentCodeIn VARCHAR(14),
		@sLevel3AgentType VARCHAR(15),
		@sIsLevel3 BIT,
		@sLocation VARCHAR(50)

	SELECT  @sLevel3AgentCodeIn = wAgentCodeIn, @sLevel3AgentType = wAgentType FROM [RollsMary].[dbo].[mAgent] WHERE wAgentCodeIn = @pAgentCodeIn AND wAgentLevel = 3
	IF @sLevel3AgentCodeIn IS NULL
	BEGIN
		SET @sIsLevel3 = 0
		SELECT 
			@sLevel3AgentCodeIn = al.wLvlAgentCodeIn,
			@sLevel3AgentType = a.wAgentType
		FROM 
			[RollsMary].[dbo].[mAgentLevel] al
		INNER JOIN
			[RollsMary].[dbo].[mAgent] a
		ON
			al.wLvlAgentCodeIn = a.wAgentCodeIn
		WHERE 
			al.wAgentCodeIn = @pAgentCodeIn 
		AND 
			al.wAgentLevel = 3
		AND
			ISNULL(al.wExpireYearMth, '') = ''
	END
	ELSE
	BEGIN
		SET @sIsLevel3 = 1
	END
	
	SELECT
		DISTINCT
			--@sIsLevel3 AS IsLevel3,
			--@sLevel3AgentType AS Level3AgentType,
			@sLocation = t.wLocation
	FROM
		[RollsMary].[dbo].[mAgentFollow] af
	LEFT JOIN
		[RollsMary].[dbo].[mTeam] t
	ON
		af.wTeamRid = t.RowID
	INNER JOIN
		[RollsMary].[dbo].[mDepartment] d
	ON
		t.wDeptRID = d.RowID
	WHERE
		af.wAgentCodeIn = @sLevel3AgentCodeIn
	AND
		af.wStatus = 'A'
	AND
		ISNULL(af.wYearMth, '') = ''
	AND
		t.wStatus = 'A'
	AND
		ISNULL(t.wYearMth, '') = ''
	AND
		t.wGroupID = 'AGENT'
	AND
		d.wCode = 'DEVELOP';

	SELECT @sIsLevel3        AS IsLevel3,
		   @sLevel3AgentType AS Level3AgentType,
		   @sLocation        AS TeamLocation;
END
 
GO

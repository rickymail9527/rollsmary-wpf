SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fnGetUserTeamsMembersAndAgents](
    @pUserRID BIGINT,
	@pAgentCodeIn VARCHAR(14),
	@pFollowerRID BIGINT
)
RETURNS @sRtnTable TABLE (
        AgentCodeIn VARCHAR(14),
        TeamRID BIGINT,
		MemberRID BIGINT,
		UserRole VARCHAR(30)
    )
AS 
BEGIN
	DECLARE @sAgentCodeIn VARCHAR(14) = ISNULL(@pAgentCodeIn, '')
    ;WITH cteAllUserTeams AS (
				SELECT wTeamRID, wRole 
				FROM 
					RollsMary.dbo.eTeamMembers AS etm WITH (nolock)
				WHERE
					etm.wStatus = 'A' 
				AND 
					ISNULL(etm.wYearMth, '') = ''
				AND
					etm.wUsrRID = @pUserRID
				UNION
				SELECT 
					wTeamRID, wRole 
				FROM 
					RollsMary.arch.vwTeamMembers AS etm WITH (nolock)
				WHERE
					etm.wStatus = 'A' 
				AND 
					ISNULL(etm.wYearMth, '') = ''
				AND
					etm.wUsrRID = @pUserRID
			),cteAllTeamMembers AS (
				SELECT 
					wUsrRID, wTeamRID
				FROM 
					RollsMary.dbo.eTeamMembers AS etm WITH (nolock)
				WHERE
					etm.wStatus = 'A' 
				AND 
					ISNULL(etm.wYearMth, '') = ''
				AND 
					(@pFollowerRID IS NULL OR etm.wUsrRID = @pFollowerRID)
				UNION
				SELECT 
					wUsrRID, wTeamRID
				FROM 
					RollsMary.arch.vwTeamMembers AS etm WITH (nolock)
				WHERE
					etm.wStatus = 'A' 
				AND 
					ISNULL(etm.wYearMth, '') = ''
				AND 
					(@pFollowerRID IS NULL OR etm.wUsrRID = @pFollowerRID)
			), cteAllAgentFollow AS (
				SELECT maf.RowID,
						maf.wAgentCodeIn	AS AgentCodeIn,
						maf.wDeptRid		AS DeptRid,
						maf.wTeamRid		AS TeamRid,
						maf.wStatus		AS Status,
						maf.wYearMth		AS YearMth,
						maf.wOrgRID 		AS OrgRID
				FROM RollsMary.dbo.mAgentFollow AS maf
				WHERE maf.wStatus = 'A' AND maf.wYearMth = '' AND (@sAgentCodeIn = '' OR maf.wAgentCodeIn = @sAgentCodeIn)
				UNION
				SELECT af.RowID,
						af.AgentCodeIn AS AgentCodeIn,
						af.DeptRid     AS DeptRid,
						af.TeamRid     AS TeamRid,
						af.Status      AS Status,
						af.YearMth     AS YearMth,
						af.OrgRID      AS OrgRID
				FROM SUNERP.dbo.AgentFollow AS af
				WHERE af.Status = 'A' AND af.YearMth = '' AND (@sAgentCodeIn = '' OR af.AgentCodeIn = @sAgentCodeIn)
			), cteAllAgentFollowDtl AS (
				SELECT mafd.RowID,
						mafd.wAgentFollowRid AS AgentFollowRid,
						mafd.wUsrRid         AS UsrRid,
						mafd.wStatus         AS Status,
						mafd.wYearMth        AS YearMth,
						mafd.wOrgRID         AS OrgRID,
						mafd.wIsMainInCharge AS IsMainInCharge,
						mafd.wIsComm         AS IsComm
				FROM RollsMary.dbo.mAgentFollowDtl AS mafd
				WHERE 
					mafd.wStatus = 'A'
				AND 
					mafd.wYearMth = ''
				AND 
					(@pFollowerRID IS NULL OR mafd.wUsrRID = @pFollowerRID)
				UNION
				SELECT afd.RowID,
						afd.AgentFollowRid AS AgentFollowRid,
						afd.UsrRid         AS UsrRid,
						afd.Status         AS Status,
						afd.YearMth        AS YearMth,
						afd.OrgRID         AS OrgRID,
						afd.IsMainInCharge AS IsMainInCharge,
						afd.IsComm         AS IsComm
				FROM SUNERP.dbo.AgentFollowDtl AS afd
				WHERE
					afd.Status = 'A'
				AND 
					afd.YearMth = ''
				AND 
					(@pFollowerRID IS NULL OR afd.UsrRID = @pFollowerRID)
			)
		INSERT INTO
			@sRtnTable
		SELECT 
			DISTINCT maf.AgentCodeIn, etm.wTeamRID, etm.wUsrRID AS MemberRID, ut.wRole AS UserRole--係parameter個user's role, 唔係個follower's role
		FROM 
			cteAllUserTeams ut
		INNER JOIN cteAllTeamMembers AS etm ON etm.wTeamRID = ut.wTeamRID		
		INNER JOIN cteAllAgentFollowDtl mafd ON etm.wUsrRID = mafd.UsrRid
		INNER JOIN cteAllAgentFollow maf ON mafd.AgentFollowRid = maf.RowID AND mafd.YearMth = maf.YearMth AND etm.wTeamRID = maf.TeamRid
		--AND
		--	(maf.AgentCodeIn = @pAgentCodeIn)
		--AND
		--	(etm.wRole = 'MANAGEMENT' OR etm.wRole LIKE '%LEADER%' OR etm.wRole LIKE '%MANAGER%')
		RETURN;
END;
GO

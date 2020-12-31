SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetFollowTeamMember_ByAgentCodeIn] (
    @pAgentCodeIn VARCHAR(14),
    @pDeptCode	   VARCHAR(30) = ''
/*
		exec [spq].[GetFollowTeamMember_ByAgentCodeIn]  '1000010180', 'DEVELOP'
	*/
)
AS
BEGIN
    SELECT
	   maf.RowID AS wAgentFollowRid,
	   mafd.RowID AS wAgentFollowDtlRid,
	   mt.RowID AS wTeamRid,
	   etm.RowID AS wTeamMemberRid,
	   mu.RowID AS wUsrRid,
	   mt.wName AS wTeamName,
	   mu.wCName AS wUsrCName,
	   md.wCName AS wDeptCName,
	   etm.wRole AS wRole,
	   mafd.wIsMainInCharge
    FROM dbo.mAgentFollow AS maf
    INNER JOIN dbo.mAgentFollowDtl AS mafd ON mafd.wAgentFollowRid = maf.RowID
    INNER JOIN dbo.mTeam AS mt ON mt.RowID = maf.wTeamRid
    INNER JOIN dbo.eTeamMembers AS etm ON etm.wTeamRID = mt.RowID
								  AND etm.wUsrRID = mafd.wUsrRid
    INNER JOIN dbo.mUsr AS mu ON mu.RowID = etm.wUsrRID
    INNER JOIN dbo.mDepartment AS md ON md.RowID = maf.wDeptRid
    WHERE maf.wAgentCodeIn = @pAgentCodeIn
		AND (   md.wCode = @pDeptCode
			   OR ISNULL(@pDeptCode, '') = ''
		    )
		AND maf.wStatus = 'A'
		AND maf.wYearMth = ''
		AND mafd.wStatus = 'A'
		AND mafd.wYearMth = ''
		AND mt.wStatus = 'A'
		AND mt.wYearMth = ''
		AND etm.wStatus = 'A'
		AND etm.wYearMth = ''
		AND mu.wStatus = 'ACTIVE'
    ORDER BY wDeptCName,
		   wTeamName,
		   mafd.wIsMainInCharge DESC,
		   wUsrCName;
END;

GO

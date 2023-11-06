SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetAgentFollowByAgentCodeIn] (

	@pAgentCodeIn VARCHAR(14)=''	
	
	)	
AS
BEGIN

     	;WITH cteAllTeamMembers AS (
				SELECT RowID, wUsrRID, wTeamRID, wStatus, wYearMth FROM Rollsmary.dbo.eTeamMembers AS etm WITH (nolock)
				UNION ALL
				SELECT RowID, wUsrRID, wTeamRID, wStatus, wYearMth FROM Rollsmary.arch.vwTeamMembers AS vtm WITH (nolock)
			), cteAllAgentFollow AS (
				SELECT maf.RowID,
                       maf.wAgentCodeIn,
                       maf.wDeptRid,
                       maf.wTeamRid,
                       maf.wStatus,
                       maf.wYearMth,
                       maf.wOrgRID 
				FROM Rollsmary.dbo.mAgentFollow AS maf
				WHERE maf.wStatus = 'A' AND maf.wYearMth = ''
				UNION ALL
				SELECT af.RowID,
					   af.AgentCodeIn AS wAgentCodeIn,
					   af.DeptRid     AS wDeptRid,
					   af.TeamRid     AS wTeamRid,
					   af.Status      AS wStatus,
					   af.YearMth     AS wYearMth,
					   af.OrgRID      AS wOrgRID
				FROM SUNERP.dbo.AgentFollow AS af
				WHERE af.Status = 'A' AND af.YearMth = ''
			), cteAllAgentFollowDtl AS (
				SELECT mafd.RowID,
                       mafd.wAgentFollowRid,
                       mafd.wUsrRid,
                       mafd.wStatus,
                       mafd.wYearMth,
                       mafd.wOrgRID,
                       mafd.wIsMainInCharge,
                       mafd.wIsComm
				FROM Rollsmary.dbo.mAgentFollowDtl AS mafd
				WHERE mafd.wStatus = 'A' AND mafd.wYearMth = ''
				UNION ALL
				SELECT afd.RowID,
					   afd.AgentFollowRid AS wAgentFollowRid,
					   afd.UsrRid         AS wUsrRid,
					   afd.Status         AS wStatus,
					   afd.YearMth        AS wYearMth,
					   afd.OrgRID         AS wOrgRID,
					   afd.IsMainInCharge AS wIsMainInCharge,
					   afd.IsComm         AS wIsComm
				FROM SUNERP.dbo.AgentFollowDtl AS afd
				WHERE afd.Status = 'A' AND afd.YearMth = ''
			)
			SELECT
		        mafd.wUsrRid AS UsrRid  ,
				mu.wUsrId AS UsrId, 
				mu.wCName AS CName,
				mu.wDept AS DeptCode,
				md.wCName AS DeptCName,
				mt.RowId AS TeamRID, 
				mt.wName AS TeamName,
	--			mu.wADAccount AS ADAccount,
		--		mu.wPrivateTelCountryCode AS PrivateTelCountryCode,
		--		mu.wPrivateTel  AS PrivateTel,
				mafd.wIsMainInCharge AS IsMainInCharge
		--		mt.wSunPeopleID AS TeamSunPeopleID
		    FROM
		    	cteAllAgentFollow maf
			INNER JOIN cteAllAgentFollowDtl mafd ON mafd.wAgentFollowRid = maf.RowID AND mafd.wYearMth = maf.wYearMth
			INNER JOIN Rollsmary.dbo.mUsr mu ON mu.RowID = mafd.wUsrRid 
			INNER JOIN cteAllTeamMembers AS etm ON etm.wUsrRID = mafd.wUsrRid AND etm.wTeamRID = maf.wTeamRid AND etm.wStatus = 'A' AND ISNULL(etm.wYearMth, '') = ''
			INNER JOIN Rollsmary.dbo.mTeam AS mt ON mt.RowID = maf.wTeamRid AND mt.wStatus = 'A' AND ISNULL(mt.wYearMth, '') = ''
			INNER JOIN Rollsmary.dbo.mDepartment AS md ON md.RowID = maf.wDeptRid
		    WHERE
		    	maf.wAgentCodeIn = @pAgentCodeIn
			AND
				maf.wStatus = 'A'
			AND 
				mafd.wStatus = 'A' 		
			AND (mu.wDept IN ('DEVELOP', 'HOUSEKEEPER')		
			AND maf.wYearMth = '' )
			


END



GO

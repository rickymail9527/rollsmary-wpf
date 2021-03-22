SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetSpecificCommissionApplicationAgentAndAgentFollowDetail] (
	@pAppRID BIGINT
)	
AS
BEGIN
	DECLARE @sIsMainInCharge CHAR(1) = 'Y',
			@sAgentCodeIn VARCHAR(14),
			@sAppliedReason NVARCHAR(MAX),
			@sSubType	   NVARCHAR(50),
			@sRollSourceType NVARCHAR(500)


			
    SELECT TOP 1 @sAgentCodeIn=aa.AgentCodeIn,@sAppliedReason=AppliedReason, @sSubType=lui.Title FROM dbo.AgentApplication	aa
    INNER JOIN  sunerp.dbo.SpecificCommissionApplication sca	 ON    aa.AppRID=sca.RowID
	INNER JOIN sunerp.dbo.SpecificCommissionApplicationDtl scad ON scad.RefRID=sca.RowID
	LEFT JOIN sunerp.dbo.LookUpItem lui ON lui.RecType='SPECIFIC_COMM_SUB_TYPE' AND lui.RecCode=scad.SubType
	WHERE aa.RecType='SPECIFICCOMM_APP'			  AND aa.RowID=@pAppRID

	SELECT @sRollSourceType=STRING_AGG(CASE WHEN scars.RollSourceType='CASH' THEN N'現金' ELSE scars.RollSourceType END , ',')  FROM dbo.AgentApplication	aa
	INNER JOIN  sunerp.dbo.SpecificCommissionApplication sca	 ON    aa.AppRID=sca.RowID
	INNER JOIN sunerp.dbo.SpecificCommissionApplicationDtl scad ON scad.RefRID=sca.RowID
	INNER JOIN dbo.SpecificCommissionApplicationRollSource scars ON scars.RefRID=scad.RowID
	WHERE aa.RecType='SPECIFICCOMM_APP'	  AND aa.RowID=@pAppRID AND scars.RecStatus='A'
				    
   
   ;WITH cteAllTeamMembers AS (
				SELECT RowID, wUsrRID, wTeamRID, etm.wRole, wStatus, wYearMth FROM Rollsmary.dbo.eTeamMembers AS etm WITH (nolock)
				WHERE etm.wStatus = 'A' AND ISNULL(etm.wYearMth, '') = '' AND etm.wRole IN ('MEMBER', 'LEADER')
				UNION ALL
				SELECT RowID, wUsrRID, wTeamRID, vtm.wRole, wStatus, wYearMth FROM Rollsmary.arch.vwTeamMembers AS vtm WITH (nolock)
				WHERE vtm.wStatus = 'A' AND ISNULL(vtm.wYearMth, '') = '' AND vtm.wRole IN ('MEMBER', 'LEADER')
			), cteAllAgentFollow AS (
				SELECT maf.RowID,
                       maf.wAgentCodeIn,
                       maf.wDeptRid,
                       maf.wTeamRid,
                       maf.wStatus,
                       maf.wYearMth,
                       maf.wOrgRID 
				FROM Rollsmary.dbo.mAgentFollow AS maf
				WHERE wAgentCodeIn = @sAgentCodeIn AND maf.wStatus = 'A' AND maf.wYearMth = ''
				UNION ALL
				SELECT af.RowID,
					   af.AgentCodeIn AS wAgentCodeIn,
					   af.DeptRid     AS wDeptRid,
					   af.TeamRid     AS wTeamRid,
					   af.Status      AS wStatus,
					   af.YearMth     AS wYearMth,
					   af.OrgRID      AS wOrgRID
				FROM SUNERP.dbo.AgentFollow AS af
				WHERE AgentCodeIn = @sAgentCodeIn AND af.Status = 'A' AND af.YearMth = ''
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
				AND (@sIsMainInCharge = '' OR mafd.wIsMainInCharge = @sIsMainInCharge)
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
				AND (@sIsMainInCharge = '' OR afd.IsMainInCharge = @sIsMainInCharge)
			)
			SELECT
				agnt.wAgentCodeIn AS AgentCodeIn,
				agnt.wAgentCode_Old AS AgentCode_Old,
				agnt.wCName AS AgntCName,
				@sAppliedReason AS AppliedReason,
				@sSubType AS SubType,
				ISNULL(@sRollSourceType,'') AS RollSourceType,
		        UsrCName,
				DeptCode,
				TeamName,
				TeamRole,
	--			mu.wADAccount AS ADAccount,
		--		mu.wPrivateTelCountryCode AS PrivateTelCountryCode,
				PrivateTel
		--		mt.wSunPeopleID AS TeamSunPeopleID
		    FROM
				RollsMary.dbo.mAgent agnt
			LEFT JOIN 
				(SELECT maf.wAgentCodeIn, mu.wCName AS UsrCName, md.wDeptCode_Display AS DeptCode, mt.wName AS TeamName,
							etm.wRole AS TeamRole, mu.wPrivateTel AS PrivateTel
				FROM cteAllAgentFollow maf
				INNER JOIN cteAllAgentFollowDtl mafd ON mafd.wAgentFollowRid = maf.RowID AND mafd.wYearMth = maf.wYearMth
				INNER JOIN Rollsmary.dbo.mUsr mu ON mu.RowID = mafd.wUsrRid AND mu.wDept IN ('DEVELOP', 'HOUSEKEEPER')
				INNER JOIN cteAllTeamMembers AS etm ON etm.wUsrRID = mafd.wUsrRid AND etm.wTeamRID = maf.wTeamRid
				INNER JOIN Rollsmary.dbo.mTeam AS mt ON mt.RowID = maf.wTeamRid AND mt.wStatus = 'A' AND ISNULL(mt.wYearMth, '') = ''
				INNER JOIN Rollsmary.dbo.mDepartment AS md ON md.RowID = maf.wDeptRid AND md.wCode IN ('DEVELOP', 'HOUSEKEEPER')
				WHERE maf.wAgentCodeIn = @sAgentCodeIn) follower
			ON agnt.wAgentCodeIn = follower.wAgentCodeIn
		    WHERE
				agnt.wAgentCodeIn = @sAgentCodeIn
			ORDER BY
				follower.TeamName,
				follower.TeamRole,
				follower.UsrCName
END



GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetManagementAgentFollowList]
AS
/*
    EXEC spq.GetManagementMonitorList '201801'
*/
--DECLARE @pYearMth AS VARCHAR(6) = '201801';
BEGIN
    SET NOCOUNT ON;

	SELECT maf.wAgentCodeIn,ma.wCName AS wAgentCName,ma.wAgentCode, ma.wAgentCode_Display, maf.wTeamRid, mt.wName AS wTeamName, 
		   mt.wSunPeopleID AS wTeamSunPeopleID, mafd.wUsrRid, mu.wUsrId, mu.wCName AS wUserCName, mu.wADAccount 
	FROM dbo.mAgentFollow maf 
	INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = maf.wAgentCodeIn AND maf.wStatus <> 'T'
	INNER JOIN dbo.mDepartment md ON maf.wDeptRid = md.RowID AND md.wActive = 'A' AND md.wCode = 'DEVELOP'
	INNER JOIN dbo.mAgentFollowDtl mafd ON maf.RowID = mafd.wAgentFollowRid AND mafd.wYearMth = maf.wYearMth AND mafd.wStatus = maf.wStatus
	INNER JOIN dbo.mTeam mt ON mt.RowId = maf.wTeamRid AND mt.wStatus = 'A'
	INNER JOIN dbo.mUsr mu ON mu.RowID = mafd.wUsrRid
	WHERE maf.wYearMth = '' AND maf.wStatus = 'A'
	ORDER BY ma.wAgentCode, mt.wName, mu.wUsrId
END

GO
GRANT EXECUTE ON  [spq].[GetManagementAgentFollowList] TO [ITUserSU]
GO

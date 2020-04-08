SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO







CREATE VIEW [testvipRpt].[vwAgentFollowingMember_VIP] AS 

WITH cteAgentFollowDtl AS (
	SELECT * FROM mAgentFollowDtl dtl WHERE dtl.wYearMth = ''
), cteAgentFollow AS (
	SELECT * FROM mAgentFollow mf WHERE mf.wYearMth = ''
), cteTeam AS (
	SELECT * FROM mTeam mt WHERE mt.wYearMth = ''
)

SELECT 		
	
	maf.wAgentCodeIn,
	ISNULL(md.wCName,'') AS wDepartment,
	ISNULL(mt.wName,'') AS wTeam,
	mu.RowID AS wUsrRid,		
	mu.wUsrId AS wUserId,
	mu.wCName AS wUserName,
	ISNULL(mu.wPrivateTelCountryCode + '-' + mu.wPrivateTel,'') AS wPhoneNo,
	mu.wADAccount,
	mafd.wIsMainInCharge,
	mafd.wUpdDt
FROM 
	cteAgentFollowDtl mafd WITH (NOLOCK)
INNER JOIN 
	cteAgentFollow maf ON  maf.RowID =mafd.wAgentFollowRid 
INNER JOIN 
	dbo.mUsr mu WITH (NOLOCK) ON mu.RowID = mafd.wUsrRid
INNER JOIN 
	dbo.mDepartment md WITH (NOLOCK) ON md.RowID = maf.wDeptRid
INNER JOIN 
	cteTeam mt WITH (NOLOCK) ON mt.RowID = maf.wTeamRid	
INNER JOIN 
	dbo.mAgent ma WITH (NOLOCK) ON ma.wAgentCodeIn = maf.wAgentCodeIn
WHERE 
	mafd.wStatus = 'A' AND maf.wStatus = 'A' AND mt.wStatus = 'A' AND md.wActive = 'A' AND mu.wStatus = 'ACTIVE' AND ma.wStatus <> 'T'








GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUNCRM_GetAgentFollow]
(
	/*
		SUN CRM 1.2.1 GetAgentFollow

		EXEC [apiGet].[SUNCRM_GetAgentFollow] '1000010233'
		EXEC [apiGet].[SUNCRM_GetAgentFollow] '1000010254'
		EXEC [apiGet].[SUNCRM_GetAgentFollow] '1000050033'
	*/

	@pAgentCodeIn AS		VARCHAR(14)
)
AS
BEGIN
     WITH cteAllFollowDept AS
     (
        SELECT
     	  maf.wAgentCodeIn,
     	  md.wCode
        FROM dbo.mAgentFollow AS maf
		INNER JOIN dbo.mAgentFollowDtl AS mafd ON mafd.wStatus = maf.wStatus AND mafd.wYearMth = maf.wYearMth AND mafd.wAgentFollowRid = maf.wOrgRID
        INNER JOIN dbo.mDepartment AS md ON md.RowID = maf.wDeptRid
		INNER JOIN dbo.mAgent AS mA ON maf.wAgentCodeIn = mA.wAgentCodeIn
        WHERE maf.wStatus = 'A'
     	    AND maf.wYearMth = ''
			AND mA.wAgentType = 'GAMBLERS'
		    AND maf.wAgentCodeIn = @pAgentCodeIn
        GROUP BY maf.wAgentCodeIn,
     		  md.wCode
     ), cteMDAgent AS (
        SELECT cafd.wAgentCodeIn
        FROM cteAllFollowDept AS cafd
        GROUP BY cafd.wAgentCodeIn
        HAVING SUM(CASE WHEN cafd.wCode = 'DEVELOP' THEN 1 ELSE 0 END) >= SUM(1) --allow multiple MD department
     )
	SELECT 
		maf.wTeamRid
		,mt.wName AS wTeamName 
		,maf.wDeptRid
		,md.wCName AS wDeptName
		,mu.wCName AS wUsrCName
		,mu.wPrivateTelCountryCode + '-' + mu.wPrivateTel AS wPhone
		,mafd.wIsMainInCharge
		,CASE WHEN ISNULL(cteMDAgent.wAgentCodeIn, '') <> '' THEN 'Y' ELSE 'N' END AS wIsMDTranFollow
		,md.wDeptCode_CRM
	FROM dbo.mAgentFollow maf 
	INNER JOIN mAgentFollowDtl mafd
	ON maf.RowID = mafd.wAgentFollowRid AND mafd.wStatus = 'A' AND mafd.wYearMth = ''
	INNER JOIN dbo.mDepartment md
	ON maf.wDeptRid = md.RowID
	AND md.wActive = 'A'
	INNER JOIN dbo.mTeam mt
	ON maf.wTeamRid = mt.RowID
	AND mt.wStatus = 'A'
	INNER JOIN dbo.mUsr mu
	ON mafd.wUsrRid = mu.RowID AND mu.wStatus = 'ACTIVE'
	LEFT JOIN cteMDAgent 
	ON cteMDAgent.wAgentCodeIn = maf.wAgentCodeIn
	WHERE maf.wAgentCodeIn  = @pAgentCodeIn AND maf.wStatus = 'A' AND maf.wYearMth = ''	
	ORDER BY wIsMainInCharge DESC,mt.wName 
	 	
END
GO

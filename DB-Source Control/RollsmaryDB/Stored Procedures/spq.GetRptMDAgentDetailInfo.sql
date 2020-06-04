SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptMDAgentDetailInfo] 
	@pAgentCodeIn VARCHAR(14),
	@pIncludeInactiveAccount AS			VARCHAR(1)
AS
BEGIN

    --DECLARE
	   --@sType		  NVARCHAR(10),
	   --@sCurYearMth  VARCHAR(6) = dbo.fnGetNowPeriodYearMonth(95);

    SET NOCOUNT ON;
    IF @@trancount = 0
	   SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

    --SELECT TOP 1 @sType = mlu.wTitle FROM fnGetAgentIdentity(@pAgentCodeIn) LEFT JOIN dbo.mLookUp AS mlu ON mlu.wCode = wAgentIdentity AND mlu.wType = 'AGENTIDENTITY';


    SELECT
	   m.wAgentCodeIn AS wAgentID,
	   m.wAgentCode_Display AS wAgentCode,
	   m.wCName AS wAgentName,
	   m.wNickName,
	   mlu.wTitle AS wAccountTypeStr,
	   ISNULL(mlu2.wTitle,'')  AS wType,
	   t.wName AS wAgentTeamName,
	   u.wUsrId AS wAgentFollowUsrId,
	   u.wCName AS wAgentFollowCName,
	   CASE WHEN ISNULL(m.wEmail,'')= '' THEN 'N' ELSE 'Y' END AS wEmail,
	   CASE WHEN ISNULL(m.wQQ,'')= '' THEN 'N' ELSE 'Y' END AS wQQ,
	   CASE WHEN ISNULL(m.wWeChat,'')= '' THEN 'N' ELSE 'Y' END AS wWeChat,
	   CASE WHEN ISNULL(m.wWhatsapp,'')= '' THEN 'N' ELSE 'Y' END AS wWhatsapp,
	   CASE WHEN ISNULL(m.wLine,'')= '' THEN 'N' ELSE 'Y' END AS wLine,
	   ISNULL(country.wCName,'') AS wNationalityName, 
	   ISNULL(cd_Pro.wCName,'') AS wProvinceCName, 
	   ISNULL(cd_City.wCName,'') AS wCityCName, 
	   ISNULL(cd_Coun.wCName,'') AS wCountryCName
	

    FROM dbo.mAgentFollow maf
    INNER JOIN mAgentFollowDtl mafdtl ON maf.wOrgRID = mafdtl.wAgentFollowRid
								 AND maf.wYearMth = mafdtl.wYearMth  AND mafdtl.wStatus = 'A'
    INNER JOIN dbo.mTeam t ON maf.wTeamRid = t.RowId AND t.wStatus = 'A'
    INNER JOIN dbo.mAgent m ON maf.wAgentCodeIn = m.wAgentCodeIn
    INNER JOIN dbo.mUsr u ON mafdtl.wUsrRid = u.RowID
					   AND u.wStatus = 'ACTIVE'
    INNER JOIN dbo.mDepartment d ON maf.wDeptRid = d.RowID
							 AND d.wActive = 'A'
							 AND d.wCode = 'DEVELOP'
	INNER JOIN dbo.mAgentExt mae
	ON mae.wAgentCodeIn = m.wAgentCodeIn
	LEFT JOIN [dbo].[mCountry] country 
		ON m.wNationality = country.wCountryCode
	LEFT JOIN [dbo].[mCountryDtl] cd_Pro 
		ON mae.wProvinceCode = cd_Pro.wCountryDtlCode
	LEFT JOIN [dbo].[mCountryDtl] cd_City 
		ON mae.wCityCode = cd_City.wCountryDtlCode
	LEFT JOIN [dbo].[mCountryDtl] cd_Coun
		 ON mae.wCountyCode = cd_Coun.wCountryDtlCode
	LEFT JOIN dbo.mLookUp mlu
			ON m.wAccountType = mlu.wCode
				AND mlu.wType = 'AGENT_ACCT_TYPE'
				AND mlu.wActive = 'Y'
	CROSS APPLY  dbo.fnGetAgentIdentity (m.wAgentCodeIn) AS fnai
	LEFT JOIN dbo.mLookUp AS mlu2 ON mlu2.wCode = fnai.wAgentIdentity AND mlu2.wType = 'AGENTIDENTITY'
    WHERE    
        maf.wYearMth = ''
		AND (m.wStatus='A' OR @pIncludeInactiveAccount='Y')
	    AND (maf.wAgentCodeIn=@pAgentCodeIn OR @pAgentCodeIn='')
		AND maf.wStatus = 'A'
	GROUP BY
		m.wAgentCodeIn,
		m.wAgentCode_Display,
		m.wCName,
		t.wName,
		u.wUsrId,
		u.wCName,
		mlu.wTitle,
		mlu2.wTitle,
		m.wNickName,
	    m.wEmail,
	    m.wQQ,
	    m.wWeChat,
	    m.wWhatsapp,
	    m.wLine,
	    country.wCName, 
	    cd_Pro.wCName, 
	    cd_City.wCName, 
	    cd_Coun.wCName,
	    mafdtl.wCurDateTime
    ORDER BY 
		mafdtl.wCurDateTime DESC

END;



GO

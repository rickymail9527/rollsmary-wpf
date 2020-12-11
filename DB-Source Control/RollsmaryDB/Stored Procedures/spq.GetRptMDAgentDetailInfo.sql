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


	;WITH  cteAgentRollDayCount AS (
			SELECT mabrd.wAgentCodeIn, COUNT(DISTINCT mabrd.wDate) AS wRollDayCount
			FROM  dbo.mAgentBalRollingDay AS mabrd 
			WHERE (mabrd.wAgentCodeIn=@pAgentCodeIn OR ISNULL(@pAgentCodeIn,'')='')
			GROUP BY mabrd.wAgentCodeIn
		), cteAgentMD AS (
			SELECT am.AgentCodeIn wAgentCodeIn, COUNT(amci.RowID) AS wCompCnt, ISNULL(ami.LoyaltyRating, '') AS wLoyaltyRating 
			FROM  SUNERP.dbo.AgentMD AS am 
			LEFT JOIN sunerp.dbo.AgentMDInfo AS ami ON ami.RefRID = am.RowID
			LEFT JOIN SUNERP.dbo.AgentMDCompInfo AS amci ON amci.RefRID = am.RowID AND amci.RecStatus = 'A'
			WHERE (am.AgentCodeIn=@pAgentCodeIn OR ISNULL(@pAgentCodeIn,'')='') AND am.RecStatus <> 'D'
			GROUP BY ISNULL(ami.LoyaltyRating, ''),
                     am.AgentCodeIn
		), cteIsCredit AS (
			SELECT ect.wAgentCodeIn,
				   (CASE
						WHEN SUM(ISNULL(ect.wCreditAmt, 0) + ISNULL(ect.wCreditCapitalAmt, 0) + ISNULL(ect.wCreditAmtYellow, 0) + ISNULL(ect.wCreditAmtForeign, 0)) > 0 THEN
							'Y'
						ELSE
							'N'
					END
				   ) AS wIsCredit
			FROM dbo.eCreditTran AS ect
			WHERE (ect.wAgentCodeIn=@pAgentCodeIn OR ISNULL(@pAgentCodeIn,'')='') AND ect.wStatus = 'O'
			GROUP BY ect.wAgentCodeIn
		),cteAgentMiss AS(
		
		SELECT 
				ma.wAgentCodeIn,
			   IIF(amd.wCompCnt = 0 AND cis.wIsCredit = 'Y', 'Y', 'N') AS wIsMDCompInfo,
			   IIF((fgai.wIsCapital = 'Y' OR fgai.wAgentType = 'AGENT') AND amd.wLoyaltyRating = '' AND cis.wIsCredit = 'Y', 'Y', 'N') AS wIsMDLoyaltyRating
			   --'N' AS wIsMDCompInfo,
			   --'N' AS wIsMDLoyaltyRating
		FROM dbo.mAgent   AS ma
		CROSS APPLY dbo.fnGetAgentIdentity(ma.wAgentCodeIn) AS fgai
		left JOIN dbo.mAgentExt        AS mae
			ON mae.wAgentCodeIn = ma.wAgentCodeIn
		left JOIN cteAgentRollDayCount AS ardc
			ON ardc.wAgentCodeIn = ma.wAgentCodeIn
		left JOIN cteAgentMD           AS amd
			ON amd.wAgentCodeIn = ma.wAgentCodeIn
		left JOIN cteIsCredit AS		cis
			ON cis.wAgentCodeIn = ma.wAgentCodeIn
		WHERE (
				  ISNULL(ma.wNickName, '') = ''
				  OR
				  (
					  ISNULL(ma.wNationality, '') = ''
					  OR
					  (
						  ISNULL(ma.wNationality, '') = 'CHN'
						  AND ISNULL(mae.wProvinceCode, '') = ''
					  )
				  )
				  OR
				  (
					  ((
						  (
							  fgai.wIsCapital = 'Y'
							  OR fgai.wAgentType = 'AGENT'
						  )
						  AND
						  (
							  amd.wCompCnt = 0
							  OR amd.wLoyaltyRating = ''
						  )
					  )
					  OR
					  (
						  fgai.wAgentType = 'GAMBLERS'
						  AND amd.wCompCnt = 0
					  ))
					  AND cis.wIsCredit = 'Y'
				  )
			  )
			  AND ardc.wRollDayCount >= 3  AND (ma.wAgentCodeIn=@pAgentCodeIn OR ISNULL(@pAgentCodeIn,'')='')
	  ),cteAgentLabel AS (	
		SELECT ma.wAgentCodeIn,
			   mae.wStopM,
			   mae.wCreditBlackList,
			   CASE WHEN SUM((ab.wCapitalAmt + ab.wForeignCapitalAmt) * ISNULL(cp.wFxRate, 1))>0 THEN 'Y'ELSE 'N'END IsShare
		FROM RollsMary.dbo.mAgent ma
		LEFT JOIN RollsMary.dbo.mAgentExt mae ON mae.wAgentCodeIn = ma.wAgentCodeIn
		LEFT JOIN RollsMary.dbo.mAgentBal ab ON ab.wAgentCodeIn=ma.wAgentCodeIn
	    LEFT JOIN RollsMary.dbo.fnGetCurrList('', 'HKD', '', '', '') AS cp ON ab.wCurrCode = cp.wCurr
		GROUP BY ma.wAgentCodeIn,
			   mae.wStopM,
			   ma.wIsDirectCreditAcc,
			   mae.wCreditBlackList
	 )
    SELECT
	   m.wAgentCodeIn AS wAgentID,
	   m.wAgentCode_Display AS wAgentCode,
	   m.wCName  AS wAgentName,
	   m.wNickName  wNickName,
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
	   ISNULL(cd_Coun.wCName,'') AS wCountryCName,
	CASE WHEN   cteam.wIsMDCompInfo = 'Y' AND cteam.wIsMDLoyaltyRating = 'Y' THEN N'業務背景 & 評級定義'  
		 WHEN   cteam.wIsMDCompInfo = 'Y' THEN N'業務背景'  
		  WHEN   cteam.wIsMDLoyaltyRating = 'Y' THEN N'評級定義'  
		  ELSE ''	END AS wDetailRemark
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
	LEFT JOIN dbo.mCountry country 
		ON m.wNationality = country.wCountryCode
	LEFT JOIN dbo.mCountryDtl cd_Pro 
		ON mae.wProvinceCode = cd_Pro.wCountryDtlCode
	LEFT JOIN dbo.mCountryDtl cd_City 
		ON mae.wCityCode = cd_City.wCountryDtlCode
	LEFT JOIN dbo.mCountryDtl cd_Coun
		 ON mae.wCountyCode = cd_Coun.wCountryDtlCode
	LEFT JOIN dbo.mLookUp mlu
			ON m.wAccountType = mlu.wCode
				AND mlu.wType = 'AGENT_ACCT_TYPE'
				AND mlu.wActive = 'Y'
	CROSS APPLY  dbo.fnGetAgentIdentity (m.wAgentCodeIn) AS fnai
	LEFT JOIN dbo.mLookUp AS mlu2 ON mlu2.wCode = fnai.wAgentIdentity AND mlu2.wType = 'AGENTIDENTITY'
	LEFT JOIN cteAgentLabel cteal ON cteal.wAgentCodeIn=maf.wAgentCodeIn 
	LEFT JOIN cteAgentMiss cteam ON cteam.wAgentCodeIn=m.wAgentCodeIn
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
	    mafdtl.wCurDateTime,
		cteam.wIsMDCompInfo,
        cteam.wIsMDLoyaltyRating
    ORDER BY 
		mafdtl.wCurDateTime DESC


END;



GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
exec [spq].[GetRptMDV5UpLvAgentInfo] '1000049270' 
*/
CREATE PROCEDURE [spq].[GetRptMDV5UpLvAgentBossInfo]
(
	-- 客戶報表 V5
	@pAgentCodeIn varchar(14)
)
AS
BEGIN	

        ;WITH cteUpLvlAgentInfo AS (
		SELECT
        aglv.wLvlAgentCodeIn AS wAgentCodeIn
		FROM  mAgentLevel aglv 		 
		INNER JOIN  magent ag ON aglv.wLvlAgentCodeIn=ag.wAgentCodeIn
		WHERE aglv.wAgentCodeIn = @pAgentCodeIn AND aglv.wAgentLevel > 2 AND aglv.wLvlAgentCodeIn != @pAgentCodeIn AND aglv.wExpireYearMth = ''
		GROUP BY aglv.wLvlAgentCodeIn
		)	
		SELECT 
		cuai.wAgentCodeIn AS wUpLvlAgentCodeIn,
		ma.wAgentCodeIn,
		ma.wAgentCode_Old,
		ma.wCName,
		ma.wNickName,
		ma.wSex,
		ma.wBirthDate,
		CONVERT(int,DATEDIFF(d, ma.wBirthDate, getdate())/365.25) AS wAge,
		ISNULL(cy.wCName, '') + (CASE WHEN (ma.wNationality = 'CHN') THEN ISNULL(province.wCName, '') + ISNULL(province.wCSuffix, '')
		 + ISNULL(city.wCName, '') + ISNULL(city.wCSuffix, '') + ISNULL(county.wCName, '') + ISNULL(county.wCSuffix, '') ELSE '' END) AS wProvince,
		 ma.wAgentLevel
		FROM magent ma
		INNER JOIN cteUpLvlAgentInfo AS cuai ON ma.wUpLvlAgentCodeIn = cuai.wAgentCodeIn
		LEFT JOIN dbo.mCountry cy ON cy.wCountryCode = ma.wNationality
	    LEFT JOIN dbo.mAgentExt ae ON ae.wAgentCodeIn = ma.wAgentCodeIn 
		LEFT JOIN dbo.mCountryDtl province ON ae.wProvinceCode = province.wCountryDtlCode
		LEFT JOIN dbo.mCountryDtl city ON ae.wCityCode = city.wCountryDtlCode
		LEFT JOIN dbo.mCountryDtl county	ON ae.wCountyCode = county.wCountryDtlCode
		WHERE ma.wAuthIdentity = 'MDBOSS'AND ma.wType = 'AUTH' AND ma.wStatus = 'A'
End





GO

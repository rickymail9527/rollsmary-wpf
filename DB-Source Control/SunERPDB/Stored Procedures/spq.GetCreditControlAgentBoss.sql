SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditControlAgentBoss]
/*
	Description:
	************
	This SP is used to get BOSS info of an Agent for CreditControl 

	Remarks: 
	********
	
	Example Execution:
	******************
	EXEC [spq].[GetCreditControlAgentBoss] '1000010180'

	*/
     @pAgentCodeIn VARCHAR(14)
AS
BEGIN
	SET NOCOUNT ON;
    /*
	DECLARE @sResult TABLE
	(
		RowID					BIGINT,
		AgentCodeIn				VARCHAR(14), -- for calling  spq.GetAgentTree
		BossNameDisplay			NVARCHAR(30), -- 姓名
		Region					NVARCHAR(100), -- 地區
		Lang					NVARCHAR(30), -- 語言 -- null
		BirthDate				DATE -- 出生日期 -- null
	)
	*/
	DECLARE 		
	@sAgentCodeIn VARCHAR(14) = @pAgentCodeIn;

	SELECT TOP (1)
	ma.RowID AS RowID,
	ma.wAgentCodeIn AS AgentCodeIn,
	ISNULL(ma.wCName, N'') + CASE WHEN ma.wNickName <> '' THEN ' (' + ma.wNickName + ')' ELSE '' END AS BossNameDisplay,
	(CASE WHEN (ma.wNationality = 'CHN') THEN ISNULL(cd_Pro.wCName, '') + ISNULL(cd_Pro.wCSuffix, '') + ISNULL(cd_City.wCName, '') + ISNULL(cd_City.wCSuffix, '') + 
															     ISNULL(cd_Coun.wCName, '') + ISNULL(cd_Coun.wCSuffix, '') + ISNULL(cd_Street.wCName, '') + ISNULL(cd_Street.wCSuffix, '') ELSE ISNULL(country.wCName, '') END) AS Region,
	ISNULL(ml2.wTitle,'') AS Lang,
	ma.wBirthDate AS BirthDate
	FROM 
	RollsMary.dbo.mAgent ma
	INNER JOIN RollsMary.dbo.mAgentExt mae
		ON mae.wAgentCodeIn = ma.wAgentCodeIn
	LEFT JOIN RollsMary.dbo.mCountryDtl cd_Pro 
		ON mae.wProvinceCode = cd_Pro.wCountryDtlCode
	LEFT JOIN RollsMary.dbo.mCountryDtl cd_City 
		ON mae.wCityCode = cd_City.wCountryDtlCode
	LEFT JOIN RollsMary.dbo.mCountryDtl cd_Coun 
		ON mae.wCountyCode = cd_Coun.wCountryDtlCode
	LEFT JOIN RollsMary.dbo.mCountryDtl cd_Street 
		ON mae.wStreetCode = cd_Street.wCountryDtlCode
    LEFT JOIN RollsMary.dbo.mLookUp ml2 
		ON ma.wLang1 = ml2.wCode
			AND ml2.wType = 'ACCT_SPOKEN'
			AND ml2.wActive = 'Y'
	LEFT JOIN RollsMary.dbo.mCountry country
		ON ma.wNationality = country.wCountryCode
	WHERE 
	ma.wUpLvlAgentCodeIn = @sAgentCodeIn
	AND ma.wAuthIdentity = 'BOSS'
	AND ma.wStatus = 'A'

END
GO

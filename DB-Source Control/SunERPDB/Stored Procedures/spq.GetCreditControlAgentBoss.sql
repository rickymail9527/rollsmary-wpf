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
	update on 07/05/2020 (May):
	OP# 37907
	信貸系統顯示人頭戶幕佬資料
	1. 客人詳細版面顯示 (如多過一個幕佬都照show)
	2. 老闆開會版面顯示
	3. SunPeople通報審批版面都要

	MD幕佬 > 幕佬 > 戶主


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
		AuthIdentity			VARCHAR(10),  身分-- addded on 07/05/2020
		AuthIdentityDisplay		NVARCHAR(10),   身分 display-- addded on 07/05/2020
		BossNameDisplay			NVARCHAR(30), -- 姓名
		Region					NVARCHAR(100), -- 地區
		Lang					NVARCHAR(30), -- 語言 -- null
		BirthDate				DATE -- 出生日期 -- null
	)
	*/
	DECLARE 		
		@sAgentCodeIn VARCHAR(14) = @pAgentCodeIn;

	;WITH cteBossList AS (
		SELECT 
			ROW_NUMBER() OVER (PARTITION BY ma.wAuthIdentity ORDER BY ma.wUpdDt DESC) AS RowNum,
			ma.RowID AS RowID,
			ma.wAgentCodeIn AS AgentCodeIn,
			ma.wAuthIdentity AS AuthIdentity, -- addded on 07/05/2020
			CASE WHEN ma.wAuthIdentity = 'MDBOSS' THEN N'MD幕佬' 
				 WHEN ma.wAuthIdentity = 'BOSS' THEN N'幕佬'
			END AS AuthIdentityDisplay, -- addded on 07/05/2020
			ISNULL(ma.wCName, N'') + CASE WHEN ma.wNickName <> '' THEN ' (' + ma.wNickName + ')' ELSE '' END AS BossNameDisplay,
			(CASE WHEN (ma.wNationality = 'CHN') THEN ISNULL(cd_Pro.wCName, '') + ISNULL(cd_Pro.wCSuffix, '') + ISNULL(cd_City.wCName, '') + ISNULL(cd_City.wCSuffix, '') + 
																		 ISNULL(cd_Coun.wCName, '') + ISNULL(cd_Coun.wCSuffix, '') + ISNULL(cd_Street.wCName, '') + ISNULL(cd_Street.wCSuffix, '') ELSE ISNULL(country.wCName, '') END) AS Region,
			ISNULL(ml2.wTitle,'') AS Lang,
			ma.wBirthDate AS BirthDate,
			CASE ma.wAuthIdentity WHEN 'MDBOSS' THEN 1 ELSE 2 END AS Seq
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
			AND ma.wAuthIdentity IN('BOSS', 'MDBOSS') -- addded on 07/05/2020
			AND ma.wStatus = 'A'		
	)
	SELECT 
        cbl.RowID,
        cbl.AgentCodeIn,
        cbl.AuthIdentity,
        cbl.AuthIdentityDisplay,
        cbl.BossNameDisplay,
        cbl.Region,
        cbl.Lang,
        cbl.BirthDate
	FROM cteBossList cbl
	WHERE cbl.RowNum = 1
	ORDER BY cbl.Seq, cbl.RowID
END
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO




CREATE VIEW [testvipRpt].[vwAgentProfile_VIP] AS 

WITH cteAgentBal AS (
	SELECT wAgentCodeIn,SUM(mab.wCapitalAmt) AS wCapitalAmt
	FROM dbo.mAgentBal mab GROUP BY mab.wAgentCodeIn
)


SELECT 
ma.wCompNo,
ma.wAgentCodeIn, 
ma.wAgentCode,
ma.wAgentCode_Old,
ma.wAgentCode_Display,
ma.wCName AS wName,
ma.wNickName,
ma.wAgentLevel,
ma.wUpLvlAgentCodeIn,
ma.wAccountType,
ma.wAgentType,
CASE WHEN ISNULL(ab.wCapitalAmt,0) > 0 THEN 'Y' ELSE 'N' END AS wIsShareholder,
ma.wStatus,
ma.wBirthDate,
ma.wSex,
ma.wCreateDate,
ma.wLineGrp,
ISNULL(mc.wCName,'') AS wCountry, --ma.wCountry,
ISNULL(mcd1.wCName + ISNULL(mcd1.wCSuffix, ''), mae.wProvinceCode) AS wProvince,--ma.wProvince,
ISNULL(mcd2.wCName + ISNULL(mcd2.wCSuffix, ''), mae.wCityCode) AS wCity,--ma.wCity,
ISNULL(mcd3.wCName + ISNULL(mcd3.wCSuffix, ''), mae.wCountyCode) AS wCounty,--ma.wCounty,
ISNULL(mlu.wTitle,ma.wLang1) AS wLang, -- ma.wLang1
ma.wUpdDt,
MAX(ed.wUpdDt) AS wPhotoUpdDt
FROM dbo.mAgent ma 
INNER JOIN dbo.mAgentExt mae
	ON mae.wAgentCodeIn = ma.wAgentCodeIn
LEFT JOIN mCountry mc
	ON ma.wNationality = mc.wCountryCode
LEFT JOIN dbo.mCountryDtl mcd1
	ON mae.wProvinceCode = mcd1.wCountryDtlCode
LEFT JOIN dbo.mCountryDtl mcd2
	ON mae.wCityCode = mcd2.wCountryDtlCode
LEFT JOIN dbo.mCountryDtl mcd3
	ON mae.wCountyCode = mcd3.wCountryDtlCode
LEFT JOIN cteAgentBal ab
	ON ma.wAgentCodeIn = ab.wAgentCodeIn
LEFT JOIN dbo.mLookUp mlu
	ON mlu.wType = 'ACCT_SPOKEN'
	AND mlu.wCode = ma.wLang1 
LEFT JOIN RollsMary_Doc.vipRpt.vwDocument ed
	ON ma.RowID = ed.wRefRID and ed.wType ='PHOTO' AND ed.wStatus ='A'
WHERE ma.wType = 'Agent' 
GROUP BY 
ma.wCompNo,
ma.wAgentCodeIn, 
ma.wAgentCode,
ma.wAgentCode_Old,
ma.wAgentCode_Display,
ma.wCName ,
ma.wNickName,
ma.wAgentLevel,
ma.wUpLvlAgentCodeIn,
ma.wAccountType,
ma.wAgentType,
CASE WHEN ISNULL(ab.wCapitalAmt,0) > 0 THEN 'Y' ELSE 'N' END ,
ma.wStatus,
ma.wBirthDate,
ma.wSex,
ma.wCreateDate,
ma.wLineGrp,
mc.wCName,
ISNULL(mcd1.wCName + ISNULL(mcd1.wCSuffix, ''), mae.wProvinceCode),
ISNULL(mcd2.wCName + ISNULL(mcd2.wCSuffix, ''), mae.wCityCode),
ISNULL(mcd3.wCName + ISNULL(mcd3.wCSuffix, ''), mae.wCountyCode),
ISNULL(mlu.wTitle,ma.wLang1),
ma.wUpdDt



GO

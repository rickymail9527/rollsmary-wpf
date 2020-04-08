SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
exec [spq].[GetRptMDV5UpLvAgentInfo] '1000049270' 
*/
CREATE PROCEDURE [spq].[GetRptMDV5UpLvAgentInfo]
(
	-- 客戶報表 V5
	@pAgentCodeIn varchar(14)
)
AS
BEGIN	

/*

	DECLARE @RESULT TABLE 
	(
		wAgentCodeIn VARCHAR(14),
		wAgentCode_Old VARCHAR(50),
		wCName NVARCHAR(50),
		wNickName NVARCHAR(50),
		wLang1 NVARCHAR(50),
		wSex CHAR(1),	
		wProvince NVARCHAR(50),
		wAgentIdentity VARCHAR(50),
		wAgentLevel VARCHAR(10),		
		wCreateDate DATE,
		wBirthDate DATE,
		wAge	INT,		
		wCreditDate      date,
		wUpLvAgentLevel INT,
		wShareDate date
	)
	Select * from @RESULT;
    RETURN;
--*/

	WITH cteCreditDate AS (
		 SELECT  ect.wAgentCodeIn,ISNULL(ectp.wCreditStartDate, ect.wCreateDate) AS wCreditDate
		 FROM dbo.eCreditTran AS ect
		 INNER JOIN dbo.mSettlePeriod AS msp ON ect.wCurDateTime BETWEEN msp.wStartDateTime AND msp.wEndDateTime AND msp.wCompNo = 95
		 LEFT JOIN dbo.eCreditTranPreset AS ectp ON ectp.wCreditTranRefRID = ect.RowID		
	),cteMaxCreditDate AS (
		SELECT wAgentCodeIn,MIN(cteCreditDate.wCreditDate) AS wCreditDate FROM cteCreditDate  GROUP BY cteCreditDate.wAgentCodeIn
	),cteAllCreditTran AS (
		SELECT RowID, wAgentCodeIn, wShareDate, wCreditExpiryDate, wCurDateTime, wStatus, wCreateDate, wUpdDt 
		FROM dbo.eCreditTran AS ect WITH (nolock) WHERE ect.wStatus = 'O'
		UNION ALL
		SELECT RowID, wAgentCodeIn, wShareDate, wCreditExpiryDate, wCurDateTime, wStatus, wCreateDate, wUpdDt  
		FROM arch.vwCreditTran AS vct WITH (nolock) WHERE vct.wStatus = 'O'
	), cteMaxCreditTranShareDate AS (
		SELECT MAX(cact.wShareDate) AS wShareDate, cact.wAgentCodeIn FROM cteAllCreditTran cact GROUP BY cact.wAgentCodeIn
	)
SELECT  aglv.wLvlAgentCodeIn AS wAgentCodeIn, 
		AG.wAgentCode_Old,
		AG.wCName,
		AG.wNickName, 
		ml.wTitle AS wLang1, 
		AG.wSex,
		ISNULL(cy.wCName, '') + (CASE WHEN (AG.wNationality = 'CHN') THEN ISNULL(province.wCName, '') + ISNULL(province.wCSuffix, '')
		 + ISNULL(city.wCName, '') + ISNULL(city.wCSuffix, '') + ISNULL(county.wCName, '') + ISNULL(county.wCSuffix, '') ELSE '' END) AS wProvince ,
		ISNULL(fnai.wAgentIdentity,'') AS wAgentIdentity,
		AG.wAccountType AS wAgentLevel, 
		AG.wCreateDate,
		AG.wBirthDate, 
		CONVERT(int,DATEDIFF(d, AG.wBirthDate, getdate())/365.25) AS wAge,
		cteCD.wCreditDate,
		aglv.wAgentLevel-2 AS wUpLvAgentLevel,
		ctsd.wShareDate AS wShareDate	   
		FROM  mAgentLevel aglv 		 
		INNER JOIN  magent ag ON aglv.wLvlAgentCodeIn=ag.wAgentCodeIn
		LEFT JOIN mLookUp ml  ON ml.wCode = AG.wLang1 AND ml.wType ='ACCT_SPOKEN'
		LEFT JOIN dbo.mCountry cy ON cy.wCountryCode = AG.wNationality
	    LEFT JOIN dbo.mAgentExt ae ON ae.wAgentCodeIn = AG.wAgentCodeIn 
	    LEFT JOIN dbo.mCountryDtl province ON ae.wProvinceCode = province.wCountryDtlCode
		LEFT JOIN dbo.mCountryDtl city ON ae.wCityCode = city.wCountryDtlCode
		LEFT JOIN dbo.mCountryDtl county	ON ae.wCountyCode = county.wCountryDtlCode
		LEFT JOIN cteMaxCreditDate cteCD ON aglv.wLvlAgentCodeIn=cteCD.wAgentCodeIn
		LEFT JOIN cteMaxCreditTranShareDate ctsd ON aglv.wLvlAgentCodeIn = ctsd.wAgentCodeIn
		CROSS APPLY  dbo.fnGetAgentIdentity (aglv.wLvlAgentCodeIn) AS fnai	
		WHERE aglv.wAgentCodeIn = @pAgentCodeIn AND aglv.wAgentLevel > 2 AND aglv.wLvlAgentCodeIn != @pAgentCodeIn AND aglv.wExpireYearMth = ''
		ORDER BY wUpLvAgentLevel DESC				

End





GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUNMD_GetAgentDatingByRowID] (
/*
	[apiGet].[SUNMD_GetAgentDatingByRowID] 99000000010002,'zh-TW'

*/
	@pRowID			BIGINT,
	@pLangCd		VARCHAR(30) = 'zh-TW'
)
AS
BEGIN
	SET NOCOUNT ON;


--DECLARE

--	@pRowID			BIGINT = '99000000010268',
--	@pLangCd		VARCHAR(30) = 'zh-TW'


	;WITH Temp AS(
SELECT 
       B.StrColumn AS wCategoryCd
FROM
(
      SELECT  StrXml = CONVERT(xml,'<root><v>' + REPLACE(StrName, ',', '</v><v>') + '</v></root>')
      FROM (SELECT et.wCategoryCd AS StrName FROM CRM.dbo.eContactTran et WHERE  et.RowID = @pRowID) C
)A
OUTER APPLY
(
      SELECT StrColumn = N.v.value('.', 'nvarchar(40)')
      FROM A.StrXml.nodes('/root/v') N(v)
)B
),
SubTemp AS(
SELECT 
       B.StrColumn AS wSubCategoryCd
FROM
(
      SELECT  StrXml = CONVERT(xml,'<root><v>' + REPLACE(StrName, ',', '</v><v>') + '</v></root>')
      FROM (SELECT et.wSubCategoryCd AS StrName FROM CRM.dbo.eContactTran et WHERE  et.RowID = @pRowID) C
)A
OUTER APPLY
(
      SELECT StrColumn = N.v.value('.', 'nvarchar(40)')
      FROM A.StrXml.nodes('/root/v') N(v)
)B
),
TypeNameTemp AS(
SELECT  STUFF(( SELECT  ',' + wTitle
                FROM    CRM.dbo.mLookUp cat
                WHERE cat.wLangCd = 'zh-TW' AND cat.wType = 'CONTACT_CATEGORY' AND cat.wStatus = 'A' AND cat.wCode IN (SELECT * FROM Temp)
              FOR XML PATH('')
              ), 1, 1, '') AS wCategoryName,@pRowID AS eContactTranRowID
              ),
SubTypeNameTemp AS(
SELECT  STUFF(( SELECT  ',' + wTitle
                FROM    CRM.dbo.mLookUp cat
                WHERE cat.wLangCd = 'zh-TW' AND cat.wType = 'CONTACT_SUB_CATEGORY' AND cat.wStatus = 'A' AND cat.wCode IN (SELECT * FROM SubTemp)
              FOR XML PATH('')
              ), 1, 1, '') AS wSubCategoryName,@pRowID AS eContactTranRowID
              )
SELECT
		et.RowID,
		et.wCompNo,
		ISNULL(CASE WHEN @pLangCd = 'en-GB' THEN mc.wEName ELSE mc.wCName END, '') AS wCompName,
		et.wContactTypeName,
		et.wRefNo,
		et.wLocation,
		et.wCategoryCd,
		cat.wCategoryName ,
        et.wSubCategoryCd,
        ISNULL(sub.wSubCategoryName, '') AS wSubCategoryName,
		et.wDeptCd,
		ISNULL(CASE WHEN @pLangCd = 'en-GB' THEN md.wEName ELSE md.wCName END, '') AS wDeptName,
		et.wExpAmount,
		et.wExpAmountCurrCode,
		CASE WHEN @pLangCd = 'en-GB' THEN curr.wEName ELSE curr.wCName END AS wExpAmountCurrCodeName,
		et.wDateFrom,
		et.wDateTo,
		et.wContactStatus,
		ISNULL(cs.wTitle, '') AS wContactStatusName,
		et.wRemark ,
		et.wStatus,
		et.wCrtDt,
		et.wCrtBy,
		CASE WHEN @pLangCd = 'en-GB' THEN mu.wName ELSE mu.wCName END AS wCrtByName,
		et.wUpdBy,
		CASE WHEN @pLangCd = 'en-GB' THEN mu2.wName ELSE mu2.wCName END AS wUpdByName,
		et.wUpdDt,
        et.wReason ,--應酬原因
        et.wPurpose ,--效益
        ISNULL(p.wTitle, '') AS wPurposeName,--效益名
        et.wAdviceRid,--意見需求編號Rowid
        ISNULL(ad.wRefNo, '') AS wAdviceName,--意見需求編號
        et.wPeriod ,--時段
        ISNULL(pd.wTitle, '') AS wPeriodName,--時段名
        et.wApprover ,--批准經理id
        ISNULL(CASE WHEN @pLangCd = 'en-GB' THEN mu3.wName ELSE mu3.wCName END, '') AS wApproverName,--批准經理名
        et.wRegion ,--地區id
        ISNULL(r.wTitle, '') AS wRegionName,--地區名
        et.wAssistantDt ,--助理交報告日期
        et.wApproverDt --經理交報告日期
	FROM CRM.dbo.eContactTran et
	LEFT JOIN TypeNameTemp cat ON cat.eContactTranRowID = et.RowID
    LEFT JOIN SubTypeNameTemp sub ON sub.eContactTranRowID = et.RowID
	LEFT JOIN CRM.dbo.mLookUp cs ON cs.wCode = et.wContactStatus AND cs.wLangCd = @pLangCd AND cs.wType = 'CONTACT_TRAN_STATUS' AND cs.wStatus = 'A'
	LEFT JOIN dbo.mCompany mc ON mc.wCompNo = et.wCompNo
	LEFT JOIN dbo.mDepartment md ON md.wCode = et.wDeptCd AND md.wUserLineGrp = '' 
	LEFT JOIN dbo.mUsr mu ON mu.RowID = et.wCrtBy
	LEFT JOIN dbo.mUsr mu2 ON mu2.RowID = et.wUpdBy
    LEFT JOIN dbo.mUsr mu3 ON mu3.RowID = et.wApprover
	LEFT JOIN dbo.mCurrency curr ON curr.wCurrCode = et.wExpAmountCurrCode
    LEFT JOIN CRM.dbo.mLookUp p ON p.wCode = et.wPurpose AND p.wLangCd = @pLangCd AND p.wType = 'CONTACT_PURPOSE' AND p.wStatus = 'A'
    LEFT JOIN CRM.dbo.eAdvice ad ON ad.RowID=et.wAdviceRid
    LEFT JOIN CRM.dbo.mLookUp pd ON pd.wCode = et.wPeriod AND pd.wLangCd = @pLangCd AND pd.wType = 'CONTACT_PERIOD' AND pd.wStatus = 'A'
    LEFT JOIN CRM.dbo.mLookUp r ON r.wCode = et.wRegion AND r.wLangCd = @pLangCd AND r.wType = 'REGION' AND r.wStatus = 'A'
	WHERE et.RowID = @pRowID
END











GO

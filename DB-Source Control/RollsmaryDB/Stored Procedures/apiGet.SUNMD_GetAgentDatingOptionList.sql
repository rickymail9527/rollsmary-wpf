SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [apiGet].[SUNMD_GetAgentDatingOptionList]	
/*
	Sun MD Api
	Exec [apiGet].[SUNMD_GetAgentDatingOptionList] 'zh-TW' 
*/
	@pLangCd		VARCHAR(30) = 'zh-TW' 
AS
BEGIN
	SET NOCOUNT ON

	Select mlu.wType, mlu.wCode, mlu.wTitle, '' AS wParentCode, '' wDepartmentCode
	From  CRM.dbo.mLookUp mlu
	Where wType in ('CONTACT_CATEGORY','CONTACT_TRAN_STATUS','TASKSHEET_STATUS','CONTACT_PURPOSE','CONTACT_PERIOD','REGION','CONTACT_SUB_CATEGORY')
	AND mlu.wStatus = 'A' AND mlu.wLangCd = @pLangCd
	UNION 
	Select 
		CASE WHEN wParentCode = '' THEN 'TASKSHEET_CODE' ELSE 'TASKSHEET_SUBCODE' END AS wType,
		tst.wCode,
		tst.wTitle,
	    tst.wParentCode,
		tst.wDepartmentCode
	From CRM.dbo.mTaskSheetType tst
	UNION
	Select
		'CURR_CODE' AS wType,
		wCurr,
		wCName,
		'',
		''
	FROM dbo.fnGetCurrList('','HKD','','','')
     UNION
	SELECT 'COMP_NO' as wType, CAST(wCompNo AS VARCHAR) as wCode, wCName as wTtile, '' as wParentCode, '' as wDepartmentCode 
	   FROM dbo.mCompany
	   where wStatus = 'A' 
    UNION
    SELECT 'DEPARTMENT_CODE' as wType, wCode as wCode,  wCName as wTtile, '' as wParentCode, wDeptCode_CRM as wDepartmentCode 
	   from dbo.mDepartment
	   where wUserLineGrp = '';

END



GO

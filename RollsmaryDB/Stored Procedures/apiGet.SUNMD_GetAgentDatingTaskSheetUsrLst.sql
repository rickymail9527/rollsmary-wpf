SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUNMD_GetAgentDatingTaskSheetUsrLst] (
/*
	[apiGet].[SUNMD_GetAgentDatingTaskSheetUsrLst] 99000000010000,'zh-TW'

*/
	@pTaskSheetRid				BIGINT,
	@pLangCd					VARCHAR(30) = 'zh-TW'
)
AS
BEGIN
	SET NOCOUNT ON;

	 SELECT tUsr.RowID,
			tUsr.wTaskSheetRid,
			tUsr.wUsrRid,
			(CASE WHEN @pLangCd = 'en-GB' THEN mUsr.wName ELSE mUsr.wCName END ) AS wUsrName,
	        tUsr.wStatus,
	        tUsr.wDeptCd,
			lu.wTitle AS wDeptName ,
	        tUsr.wRemark,
	        tUsr.wCrtDt,
	        tUsr.wCrtBy,
			(CASE WHEN @pLangCd = 'en-GB' THEN pUsr.wName ELSE pUsr.wCName END ) AS wCrtByName,
	        tUsr.wUpdDt,
	        tUsr.wUpdBy,
			(CASE WHEN @pLangCd = 'en-GB' THEN uUsr.wName ELSE uUsr.wCName END ) AS wUpdByName
    FROM   [CRM].[dbo].[eTaskSheetUsr] tUsr
	LEFT JOIN  [RollsMary].[dbo].[mUsr]  mUsr ON mUsr.RowID = tUsr.wUsrRid
	LEFT JOIN  [RollsMary].[dbo].[mUsr]  pUsr ON pUsr.RowID = tUsr.wCrtBy
	LEFT JOIN  [RollsMary].[dbo].[mUsr]  uUsr ON uUsr.RowID = tUsr.wUpdBy
	LEFT JOIN CRM.dbo.mLookUp lu ON lu.wType = 'DEPARTMENT'
			AND lu.wLangCd = @pLangCd
            AND lu.wCode = tUsr.wDeptCd
    WHERE   wTaskSheetRid=@pTaskSheetRid;
END










GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE VIEW [dbo].[vwAgentRemarkHis]
AS

WITH cteLocationStr AS (
	SELECT 
		arh.RowID,
		STUFF(
		(SELECT      ',' + lu.wCName
			FROM      (SELECT wCode, wCName FROM mDepartment WHERE wUserLineGrp = arh.wUserLineGrp) AS lu
			WHERE      ',' + arh.wLocation + ',' LIKE '%,' + lu.wCode + ',%'
			FOR XML PATH('')), 1, 1, '') AS wLocationStr
FROM 
	mAgentRemarkHis arh
WHERE 
	ISNULL(arh.wLocation,'') != ''
)

SELECT     
	arh.RowID, arh.wCompNo, arh.wCageCodeIn, arh.wAgentCodeIn, arh.wCurDateTime, arh.wForCompNo, arh.wRemark, arh.wLocation, arh.wImportance, 
	arh.wExpireDatetime, arh.wCrtBy, arh.wUserLineGrp, arh.wType, arh.wUpdBy, arh.wUpdDt, arh.wCrtDept, arh.wForFunction,
    c.wCName AS wForCompCName, a.wAgentCode, 
	a.wCName AS wAgentCName, uc.wCName AS wCrtByCName, uu.wCName AS wUpdByCName, uc.wUsrId
	,(CASE WHEN ISNULL(arh.wLocation,'') = '' THEN N'集團'  ELSE loc.wLocationStr END) AS wTitle
	,a.wLineGrp, a.wViewGrp,
    loc.wLocationStr, a.wAgentCode_Display
FROM         
	dbo.mAgentRemarkHis AS arh 
LEFT JOIN
	cteLocationStr AS loc ON arh.RowID = loc.RowId
LEFT JOIN
	mCompany AS c ON arh.wForCompNo = c.wCompNo 
LEFT JOIN
	mAgent AS a ON arh.wAgentCodeIn = a.wAgentCodeIn 
LEFT JOIN
	dbo.mUsr AS uc ON arh.wCrtBy = uc.RowID 
LEFT JOIN
	dbo.mUsr AS uu ON arh.wUpdBy = uu.RowID

GO

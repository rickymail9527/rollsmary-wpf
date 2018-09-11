SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetAgentRemarkHis]
(
	@pLineGrp		NVARCHAR(10)
)
AS
BEGIN
SET NOCOUNT ON;

;WITH cteLocationStr AS (
	SELECT 
		arh.RowID,
		STUFF(
		(SELECT      ',' + lu.wCName
			FROM      (SELECT wCode, wCName FROM mDepartment WHERE wUserLineGrp = @pLineGrp) AS lu
			WHERE      ',' + arh.wLocation + ',' LIKE '%,' + lu.wCode + ',%'
			FOR XML PATH('')), 1, 1, '') AS wLocationStr
FROM 
	mAgentRemarkHis arh
LEFT JOIN
	mAgent a ON arh.wAgentCodeIn = a.wAGentCodeIn
WHERE 
	ISNULL(arh.wLocation,'') != ''
)

SELECT     
	arh.RowID, arh.wCompNo, arh.wCageCodeIn, arh.wAgentCodeIn, arh.wCurDateTime, arh.wForCompNo, arh.wRemark, arh.wLocation, arh.wImportance, 
	arh.wExpireDatetime, arh.wCrtBy, arh.wUserLineGrp, arh.wType, arh.wUpdBy, arh.wUpdDt, c.wCName AS wForCompCName, a.wAgentCode, 
	a.wCName AS wAgentCName, uc.wCName AS wCrtByCName, uu.wCName AS wUpdByCName, uc.wUsrId, MLP.wCName, a.wLineGrp,
    loc.wLocationStr
FROM         
	dbo.mAgentRemarkHis AS arh 
LEFT JOIN
	cteLocationStr AS loc ON arh.RowID = loc.RowId
LEFT OUTER JOIN
                      dbo.mCompany AS c ON arh.wForCompNo = c.wCompNo LEFT OUTER JOIN
                      dbo.mAgent AS a ON arh.wAgentCodeIn = a.wAgentCodeIn LEFT OUTER JOIN
                      dbo.mUsr AS uc ON arh.wCrtBy = uc.RowID LEFT OUTER JOIN
                      dbo.mUsr AS uu ON arh.wUpdBy = uu.RowID LEFT OUTER JOIN
                      dbo.mDepartment AS MLP ON arh.wLocation = MLP.wCode AND arh.wUserLineGrp = MLP.wUserLineGrp
    
END




GO

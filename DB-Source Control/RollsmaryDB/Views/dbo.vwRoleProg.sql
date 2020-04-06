SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO




CREATE VIEW [dbo].[vwRoleProg]
AS
SELECT	COALESCE(src.wCompNo, '') AS wCompNo, COALESCE(src.wCageCodeIn, '') AS wCageCodeIn,
		COALESCE(src.wSort, '') AS wSort, (space(3 * (len(wSort)-2))+ wCTitle) as wCTitleSort,	
		(space(3 * (len(wSort)-2))+ wETitle) as wETitleSort,	
		space(3 * (len(wSort)-2)) as wTitleIndent,
		(CASE WHEN src.wInMenu='Y' Or src.wInRoleDef='Y' THEN 'Y' ELSE 'N' END) as wIsShow,
		COALESCE(src.wRoleRid, 0) AS wAvailRoleRid,	COALESCE(src.wLineGrp, '') AS wAvailLineGrp,	
		COALESCE(src.wRoleCd, '') AS wAvailRoleCd, src.wParentCd, src.wProgCd, src.wCTitle,	src.wETitle,	
		COALESCE(rp.wRoleRid, '-1') AS wRoleRid,
        COALESCE(rp.wRoleCd, 'Default') AS wRoleCd, COALESCE(rp.wAdd, 'N') AS wCanAdd,
        COALESCE(rp.wUpd, 'N') AS wCanUpd, COALESCE(rp.wDel, 'N') AS wCanDel,
        COALESCE(rp.wExp, 'N') AS wCanExp, COALESCE(rp.wPnt, 'N') AS wCanPnt,
        COALESCE(rp.wUpdBy, '0') AS wUpdBy, rp.wUpdDt, src.wPath, src.wAdd,
        src.wUpd, src.wDel, src.wPnt, src.wExp, src.wInRoleDef
    FROM dbo.mRoleProg rp
    RIGHT JOIN (SELECT r.RowID as wRoleRid, r.wCompNo, r.wCageCodeIn, p.wSort, p.wParentCd, p.wInMenu, r.wRoleCd, r.wLineGrp, p.wProgCd, 
			p.wCTitle, p.wETitle, wPath, wAdd, wUpd, wDel, wPnt, wExp, wInRoleDef
        FROM dbo.mRole r
        RIGHT JOIN dbo.mProg p ON 1 = 1) AS src
    ON rp.wRoleRid = src.wRoleRid AND rp.wProgCd = src.wProgCd



GO

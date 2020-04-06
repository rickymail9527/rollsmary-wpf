SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO




CREATE VIEW [dbo].[vwRole]
AS
Select  r.RowID as wRoleRid, r.wCompNo, r.wCageCodeIn, r.wRoleCd, r.wTitle, r.wLineGrp, r.wCrtBy, r.wCrtDt, r.wUpdBy, r.wUpdDt,
		c.wCName as wCompCName, c.wEName as wCompEName, c.wSortSeq as wCompSeq, c.wUserGrp,
		p.wCName as wUpdCName, p.wName as wUpdEName 
	From mRole r
	Left Join mCompany c on c.wCompNo = r.wCompNo
	Left Join mUsr p on p.RowId = r.wUpdBy







GO

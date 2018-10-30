SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE VIEW [dbo].[vwUsr]
AS
Select r.RowID, r.wCompNo, r.wCageCodeIn, r.wUsrId, r.wPass, r.wRoleCd, r.wTitle, r.wCName, r.wName, r.wEmail, r.wStatus, r.wDept,
		r.wLstLogin, r.wLstFailed, r.wFailCnt, r.wCrtBy, r.wCrtDt, r.wUpdBy, r.wUpdDt, r.wTerminationDate, r.wActionCode, r.wLineGrp,
        r.wSysLang,
		c.wCName as wCompCName, c.wEName as wCompEName, c.wSortSeq as wCompSeq, c.wUserGrp, k.wCName as wDeptDesc,
		p.wCName as wUpdCName, p.wName as wUpdEName 
	From mUsr r
	Left Join mCompany c on c.wCompNo = r.wCompNo
	Left Join mDepartment k on k.wCode = r.wDept and k.wUserLineGrp=r.wLineGrp
	Left Join mUsr p on p.RowId = r.wUpdBy





GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE view [scvfin].[vwUsr_Cust] as
select a.rowid, a.wUsrId, a.wRoleCd, a.wTitle, a.wCName, a.wName, 
a.wNickName, b.wCName as wDept, a.wADAccount, a.wPrivateTelCountryCode, a.wPrivateTel,
a.wUpdBy, a.wUpdDt, a.wStatus
from mUsr a left join mDepartment b on a.wDept = b.wCode
where b.wUserLineGrp = '';
GO

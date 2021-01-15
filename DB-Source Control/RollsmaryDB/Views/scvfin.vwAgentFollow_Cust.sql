SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
create view [scvfin].[vwAgentFollow_Cust] as
select a.wAgentCodeIn, a.wUpdDt as wAFUpdDt, b.wUsrRid, b.wIsMainInCharge, b.wIsComm, b.wUpdDt as wAFDUpdDt, 
c.wName as wTeam, c.wGroupID, c.wSunPeopleID, c.wExcludeMDKPI, c.wKPIDevelopmentRateType, c.wIncludeCreditRatioTarget, c.wUpdDt as wTUpdDt,
d.wCName as wDept
from rollsmary.dbo.mAgentFollow a inner join rollsmary.dbo.mAgentFollowDtl b on a.RowID = b.wAgentFollowRid
inner join rollsmary.dbo.mTeam c on a.wTeamRid  = c.RowId
inner join rollsmary.dbo.mDepartment d on a.wDeptRid = d.RowID
where a.wYearMth = '' and a.wStatus = 'A'
and b.wYearMth = '' and b.wStatus = 'A'
and c.wYearMth = '' and c.wStatus = 'A'
and d.wUserLineGrp = '';
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE VIEW
[scvmd].[vwAgentFollow_Cust]
AS
(SELECT
a.wAgentCodeIn, a.wUpdDt AS wAFUpdDt, b.wUsrRid, b.wIsMainInCharge, b.wIsComm, b.wUpdDt AS wAFDUpdDt, 
c.wName AS wTeam, c.wGroupID, c.wSunPeopleID, c.wExcludeMDKPI, c.wKPIDevelopmentRateType, c.wIncludeCreditRatioTarget, c.wUpdDt AS wTUpdDt,
d.wCName AS wDept
FROM
mAgentFollow a with (nolock)
inner join mAgentFollowDtl b with (nolock)
on a.RowID = b.wAgentFollowRid
inner join mTeam c with (nolock)
on a.wTeamRid  = c.RowID
inner join mDepartment d with (nolock)
on a.wDeptRid = d.RowID
where a.wYearMth = '' and a.wStatus = 'A'
and b.wYearMth = '' and b.wStatus = 'A'
and c.wYearMth = '' and c.wStatus = 'A'
and d.wUserLineGrp = '')
GO

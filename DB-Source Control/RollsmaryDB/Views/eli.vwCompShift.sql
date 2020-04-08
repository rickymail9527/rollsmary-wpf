SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE VIEW [eli].[vwCompShift]
AS
select s.RowID, s.wCompNo, s.wCageCodeIn, s.wDate, s.wShift, s.wStartDateTime, s.wEndDateTime, wComplete, s.wUpdBy, s.wUpdDt,
	sp.wPeriodCodeIn, sp.wYear, sp.wMonth, sp.wPeriod, 
	c.wCName as wCompCName, c.wEName as wCompEName, c.wSortSeq as wCompSeq,
	cg.wCName as wCageCName, cg.wEName as wCageEName,
	p.wCName as wUpdCName, p.wName as wUpdEName	
	From eCompShift s
	Left Join mCompany c WITH (NOLOCK) on c.wCompNo=s.wCompNo
	Left Join mCage cg WITH (NOLOCK) on cg.wCompNo=s.wCompNo and cg.wCageCodeIn=s.wCageCodeIn
	Left Join mUsr p WITH (NOLOCK) on p.RowId = s.wUpdBy 
	Left Join mSettlePeriod sp on sp.wCompNo = s.wCompNo and s.wDate between wStartDate And wEndDate






GO

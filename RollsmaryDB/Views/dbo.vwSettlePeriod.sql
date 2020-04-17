SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE VIEW [dbo].[vwSettlePeriod]
AS
Select s.RowID, s.wCompNo, s.wPeriodCodeIn, s.wYear, s.wMonth, s.wPeriod, s.wStartDate, s.wEndDate, 
	s.wStartDateTime, s.wEndDateTime, s.wUpdBy, s.wUpdDt, (s.wYear + ' / ' + wMonth) as wYearMth,
	c.wCName as wCompCName, c.wEName as wCompEName, c.wSortSeq as wCompSeq, c.wLocationGrp,
	p.wCName as wUpdCName, p.wName as wUpdEName
	From mSettlePeriod s
	Left Join mCompany c on c.wCompNo = s.wCompNo
	Left Join mUsr p on p.RowId = s.wUpdBy 














GO

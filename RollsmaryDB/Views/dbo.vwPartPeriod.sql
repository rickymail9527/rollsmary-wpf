SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE VIEW [dbo].[vwPartPeriod]
AS
SELECT RowID, wCompNo, wPeriodCodeIn, wYear, wMonth, wPeriod, wStartDate, wEndDate, wUpdBy, wUpdDt,
	   (wYear + wMonth) as wYearMth, (wYear +'-'+ wMonth) as wYearMthStr	
	From mSettlePeriod Where 
		Convert(datetime, DATEDIFF(dd, 0, GETDATE())) >= wStartDate And
		Convert(datetime, DATEDIFF(dd, 0, DateAdd(m, -6, GETDATE()))) <= wStartDate




GO

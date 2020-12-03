SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
create view [scvfin].[vwCurrencyPeriod] AS 
select RowID, wCompNo, wCurrCode, wFxRate, wFxRateDivide, wToCurrCode, wYearMth, wType, wDate
from mCurrencyPeriod;
GO

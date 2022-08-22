SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
create view [scvit].[vwCountry] as
select rowid, wCountryCode, wCName, wEName, wDialCode 
from mCountry;
GO

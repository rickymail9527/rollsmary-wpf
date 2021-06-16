SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
create view [scvfin].[vwCountryDtl] as
select rowid, wCountryDtlCode, wRefRID, wCName, wEName, wLevel, 
wCSuffix 
from mCountryDtl;
GO

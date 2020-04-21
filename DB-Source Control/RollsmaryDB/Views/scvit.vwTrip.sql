SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
create view [scvit].[vwTrip] as
select rowid, wAgentCodeIn, wTripTitle, wLocationGrp, wStartDateTime, wEndDateTime,  
wType, wTripType, wRemark, wStatus, wCreateDateTime, wCreateBy,
wUpdDt, wUpdBy
from eTrip;
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
create view [scvit].[vwLookUp] as
select wType, 
wCode, 
wSeqNo,
wTitle,
wActive
from mLookUp
where wType in ('MD_IDENTITY', 'MD_SERCOUNTER', 'MD_SWITCHEDCOMM', 'MD_TRANFOLLOW', 'MD_VISFATOR');
GO

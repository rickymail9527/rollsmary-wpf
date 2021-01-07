SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
create view [scvfin].[vwTable] as
select rowid, wCompNo, wTableCodeIn, wRoomCName, wRoomEName, wTableCName, 
wTableEName, wRemark, wStatus, wUpdDt, wGameRid 
from mTable;
GO

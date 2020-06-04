SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE VIEW
[scvvip].[vwTable]
AS
SELECT
RowID, wCompNo, wTableCodeIn, wRoomCName, wRoomEName, wTableCName, 
wTableEName, wRemark, wStatus, wUpdDt, wGameRid 
FROM
mTable with (nolock)
GO

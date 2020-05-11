SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
create view [scvit].[vwContactTranUsr] as
select RowID, wContactTranRid, wUsrRid, wStatus
from eContactTranUsr;
GO

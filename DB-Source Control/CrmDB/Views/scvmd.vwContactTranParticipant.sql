SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
create view [scvmd].[vwContactTranParticipant] as
select RowID, wContactTranRid, wAgentCodeIn, wParticipated, wStatus
from eContactTranParticipant;
GO

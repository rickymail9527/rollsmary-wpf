SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
create view [scvfin].[vwProgramCentreExchangeLog] as
select RowID, ProgramCentreRID, SeqNo, TranType, AgentCodeIn, CurrCode,
Amount, Remark, RecStatus, UpdDT, UpdBy
from ProgramCentreExchangeLog where RecStatus = 'A';
GO

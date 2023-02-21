SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
create view [scvit].[vwPokerAgentRoll] as
select RowID, AgentCodeIn, CompNo, CurrCode, ChipCode, FxRate,
CapitalAmt, ChipAmt, TableChipAmt, WinLossAmt, StartDT, EndDT,
SysRemark, RecStatus, RecStage, UpdDT, UpdBy, CompCommRate,
AgentCommRate, CrtTimestamp, CrtBy
from PokerAgentRoll;
GO

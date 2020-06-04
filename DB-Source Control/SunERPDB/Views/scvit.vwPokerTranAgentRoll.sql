SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
create view [scvit].[vwPokerTranAgentRoll] as
select RowID, PokerAgentRollRID, AgentCodeIn, SeatID, SeatType, RecStatus, 
StartDT, EndDT, UpdDT, UpdBy, ChipAmt, TableChipAmt, 
WinLossAmt, CrtTimestamp, CrtBy, PlayType, CustType, CustCName, 
CustNickName
from PokerTranAgentRoll;
GO

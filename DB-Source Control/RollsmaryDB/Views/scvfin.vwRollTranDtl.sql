SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
create view [scvfin].[vwRollTranDtl] as
select RowID, wCompNo, wTranNo, wSeqNo, wDate, wShift, 
wPeriodCodeIn, wRollDateTime, wCashType, wRolling, wRemark, wSetType, 
wUpdBy, wUpdDt, wYear, wMonth, wAgentCodeIn, wCurrCode, 
wFxRate, wRollingHKD
from eRollTranDtl;
GO

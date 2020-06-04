SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
create view [scvfin].[vwProgramCentreSettle] as
select RowID, ProgramCentreRID, RecStatus, CurrCode, LocationGrp, RollingAmt, CommAmt, CommAmtHKD, RewardsAmt, RewardsAmtHKD, ExpFreeAmt, ExpFreeAmtHKD, 
ExpAmt, ExpAmtHKD, FxRate, NetCommAmt, NetCommAmtHKD, NetRewardsAmt, NetRewardsAmtHKD, UpdDT, UpdBy
from ProgramCentreSettle where RecStatus = 'A';
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
create view [scvfin].[vwProgramCentreDtl] as
select RowID, ProgramCentreRID, RefTable, RefRID, RefNo, RecType, TranType, CurrCode, Amount,
RecStatus, UpdDT, UpdBy
from ProgramCentreDtl;
GO

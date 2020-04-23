SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
create view [scvit].[vwProgram] as
select RowID, ProgramGroupRID, RefNo, ProgramName, RecStatus, CurrCode, ShowType, RollingMultipleSet, CapitalType, CapitalAmt, UpdDT, UpdBy
from Program;
GO

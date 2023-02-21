SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
create view [scvfin].[vwProgramCompSet] as
select RowID, ProgramDtlRID, CompNo, UpdDT, UpdBy 
from ProgramCompSet;
GO

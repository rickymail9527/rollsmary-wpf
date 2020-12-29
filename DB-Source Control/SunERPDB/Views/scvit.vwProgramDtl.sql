SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
create view [scvit].[vwProgramDtl] as
select RowID, ProgramRID, ProgramDtlName, RecStatus, UpdDT, UpdBy 
from ProgramDtl;
GO

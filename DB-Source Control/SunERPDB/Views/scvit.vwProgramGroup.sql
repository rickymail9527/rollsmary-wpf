SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
create view [scvit].[vwProgramGroup] as
select RowID, GroupName, StartDate, EndDate, RecStatus, UpdDT, UpdBy 
from ProgramGroup;
GO

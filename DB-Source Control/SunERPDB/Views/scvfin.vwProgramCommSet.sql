SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

create view [scvfin].[vwProgramCommSet] as
SELECT RowID, CrtTimestamp, CommRate, RewardsRate, ProgramDtlRID, RangeStart,
RangeEnd, UpdDT, UpdBy
FROM ProgramCommSet;
GO

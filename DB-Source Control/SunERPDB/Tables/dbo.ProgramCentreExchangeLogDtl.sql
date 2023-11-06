CREATE TABLE [dbo].[ProgramCentreExchangeLogDtl]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[ProgramCentreExchangeRID] [bigint] NOT NULL,
[ProgramCentreRID] [bigint] NOT NULL
)
GO
ALTER TABLE [dbo].[ProgramCentreExchangeLogDtl] ADD CONSTRAINT [PK_ProgramCentreExchangeLogDtl] PRIMARY KEY CLUSTERED ([RowID])
GO

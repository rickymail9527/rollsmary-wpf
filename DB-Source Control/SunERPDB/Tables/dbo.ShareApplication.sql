CREATE TABLE [dbo].[ShareApplication]
(
[RowID] [bigint] NOT NULL,
[CapitalTranRID] [bigint] NULL
)
GO
ALTER TABLE [dbo].[ShareApplication] ADD CONSTRAINT [PK__ShareApp__FFEE7451F06C8709] PRIMARY KEY CLUSTERED  ([RowID])
GO

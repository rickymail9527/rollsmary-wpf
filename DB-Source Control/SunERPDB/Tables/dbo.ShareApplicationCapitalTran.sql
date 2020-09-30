CREATE TABLE [dbo].[ShareApplicationCapitalTran]
(
[RowID] [bigint] NOT NULL,
[ShareAppRID] [bigint] NOT NULL,
[CapitalTranRID] [bigint] NOT NULL,
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL,
[CreatedBy] [bigint] NOT NULL,
[UpdDt] [datetime2] NOT NULL,
[UpdBy] [bigint] NOT NULL
)
GO
ALTER TABLE [dbo].[ShareApplicationCapitalTran] ADD CONSTRAINT [PK__ShareApp__FFEE7451695DE8C3] PRIMARY KEY CLUSTERED  ([RowID])
GO

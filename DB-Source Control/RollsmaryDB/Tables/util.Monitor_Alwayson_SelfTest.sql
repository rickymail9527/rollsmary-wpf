CREATE TABLE [util].[Monitor_Alwayson_SelfTest]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[KeyValue] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [util].[Monitor_Alwayson_SelfTest] ADD CONSTRAINT [PK__Monitor___FFEE745180F0A996] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

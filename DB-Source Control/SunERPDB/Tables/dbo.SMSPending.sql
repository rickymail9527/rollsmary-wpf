CREATE TABLE [dbo].[SMSPending]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[SMSType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[DisplayType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[DBName] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[TableName] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[ColName] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RefRID] [bigint] NULL,
[RefNo] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL,
[SendDateTime] [datetime2] NULL,
[UpdDT] [datetime2] NOT NULL
)
GO
ALTER TABLE [dbo].[SMSPending] ADD CONSTRAINT [PK_SMSPending] PRIMARY KEY CLUSTERED ([RowID])
GO
CREATE NONCLUSTERED INDEX [IdxSMSPending_01] ON [dbo].[SMSPending] ([SMSType], [DisplayType], [DBName], [TableName], [ColName], [RefRID], [RefNo], [RecStatus])
GO

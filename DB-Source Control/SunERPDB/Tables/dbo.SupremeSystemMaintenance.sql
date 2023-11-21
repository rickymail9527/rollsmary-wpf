CREATE TABLE [dbo].[SupremeSystemMaintenance]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_SupremeSystemMaintenance_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[LangCode] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_SupremeSystemMaintenance_LangCode] DEFAULT (''),
[MessageText] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_SupremeSystemMaintenance_MessageText] DEFAULT (''),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_SupremeSystemMaintenance_RecStatus] DEFAULT ('A'),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_SupremeSystemMaintenance_UpdBy] DEFAULT ((1000000000)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_SupremeSystemMaintenance_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
)
GO
ALTER TABLE [dbo].[SupremeSystemMaintenance] ADD CONSTRAINT [PK_SupremeSystemMaintenance] PRIMARY KEY CLUSTERED ([RowID])
GO

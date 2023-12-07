CREATE TABLE [dbo].[SupremeAdmin]
(
[UserRID] [bigint] NOT NULL,
[AdminName] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_SupremeAdmin_RecStatus] DEFAULT ('A'),
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_SupremeAdmin_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_SupremeAdmin_UpdBy] DEFAULT ((1000000000)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_SupremeAdmin_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
)
GO
ALTER TABLE [dbo].[SupremeAdmin] ADD CONSTRAINT [PK_SupremeAdmin] PRIMARY KEY CLUSTERED ([UserRID])
GO

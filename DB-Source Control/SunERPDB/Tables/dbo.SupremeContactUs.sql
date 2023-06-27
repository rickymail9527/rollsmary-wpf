CREATE TABLE [dbo].[SupremeContactUs]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_SupremeContactUs_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[DialCode] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_SupremeContactUs_DialCode] DEFAULT (''),
[Tel] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_SupremeContactUs_Tel] DEFAULT (''),
[DialCodeSMS] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_SupremeContactUs_DialCode_SMS] DEFAULT (''),
[TelSMS] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_SupremeContactUs_Tel_SMS] DEFAULT (''),
[SeqNo] [int] NOT NULL CONSTRAINT [DF_SupremeContactUs_SeqNo] DEFAULT ((0)),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_SupremeContactUs_RecStatus] DEFAULT ('A'),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_SupremeContactUs_UpdBy] DEFAULT ((1000000000)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_SupremeContactUs_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
)
GO
ALTER TABLE [dbo].[SupremeContactUs] ADD CONSTRAINT [PK_SupremeContactUs] PRIMARY KEY CLUSTERED ([RowID])
GO

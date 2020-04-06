CREATE TABLE [dbo].[PitContactLog]
(
[RowID] [bigint] NOT NULL CONSTRAINT [DF_PitContactLog_RowID] DEFAULT ((0)),
[PitContactRID] [bigint] NOT NULL CONSTRAINT [DF_PitContactLog_PitContactRID] DEFAULT ((0)),
[PitTranRID] [bigint] NOT NULL CONSTRAINT [DF_PitContactLog_PitTranRID] DEFAULT ((0)),
[Step] [int] NOT NULL CONSTRAINT [DF_PitContactLog_Step] DEFAULT ((1)),
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_PitContactLog_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[ContactCode] [varchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitContactLog_ContactCode] DEFAULT (''),
[PersonalizedContactType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitContactLog_PersonalizedContactType] DEFAULT (''),
[ContactContentCode] [varchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitContactLog_ContactContentCode] DEFAULT (''),
[PitAuthType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitContactLog_PitAuthType] DEFAULT (''),
[ReferRID] [bigint] NOT NULL CONSTRAINT [DF_PitContactLog_ReferRID] DEFAULT ((0)),
[CustName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitContactLog_CustName] DEFAULT (''),
[ContactDetail] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitContactLog_ContactDetail] DEFAULT (''),
[CreateBy] [bigint] NOT NULL CONSTRAINT [DF_PitContactLog_CreateBy] DEFAULT ((0)),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_PitContactLog_UpdBy] DEFAULT ((0)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_PitContactLog_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO

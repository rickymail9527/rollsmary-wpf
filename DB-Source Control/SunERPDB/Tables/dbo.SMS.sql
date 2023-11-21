CREATE TABLE [dbo].[SMS]
(
[RowID] [bigint] NOT NULL,
[CompNo] [int] NOT NULL,
[CageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__SMS__CageCodeIn__5B9BBB8B] DEFAULT ('1000000001'),
[Date] [date] NOT NULL,
[CurDateTime] [datetime2] NOT NULL CONSTRAINT [DF__SMS__CurDateTime__10966653] DEFAULT ([dbo].[fnUTC8Now]()),
[Shift] [char] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[SendGrp] [varchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Message] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[SendDateTime] [datetime2] NULL,
[Type] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[LineGrp] [nvarchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[RecStatus] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[UpdBy] [bigint] NULL,
[UpdDT] [datetime2] NULL CONSTRAINT [DF__SMS__UpdDt__118A8A8C] DEFAULT ([dbo].[fnUTC8Now]()),
[RelatedAgentCodeIn] [varchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[RoomID] [smallint] NULL CONSTRAINT [DF__SMS__RoomId__5C8FDFC4] DEFAULT ((0)),
[IsSentUpLvl] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF_SMS_IsSentUpLvl] DEFAULT ('N'),
[BatchNo] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[AgentLevel] [int] NULL,
[ReferRID] [bigint] NULL,
[RefUUID] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_SMS_RefUUID] DEFAULT (''),
[ActionDT] [datetime2] NULL,
[SendType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Archive] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__SMS__Archive__1466F737] DEFAULT ('N'),
[Sender] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_SMS_Sender] DEFAULT ('')
)
GO
ALTER TABLE [dbo].[SMS] ADD CONSTRAINT [PK__SMS__FFEE74511AC9B2C3] PRIMARY KEY CLUSTERED ([RowID])
GO
CREATE NONCLUSTERED INDEX [SMS_idx01] ON [dbo].[SMS] ([CurDateTime] DESC, [Type])
GO

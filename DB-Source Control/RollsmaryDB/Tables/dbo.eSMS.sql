CREATE TABLE [dbo].[eSMS]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eSMS__wCageCodeI__5B9BBB8B] DEFAULT ('1000000001'),
[wDate] [date] NOT NULL,
[wCurDateTime] [datetime2] NOT NULL DEFAULT ([dbo].[fnUTC8Now]()),
[wShift] [char] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSendGrp] [varchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wMessage] [nvarchar] (4000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSendDateTime] [datetime2] NULL,
[wType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wLineGrp] [nvarchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wStatus] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL DEFAULT ([dbo].[fnUTC8Now]()),
[wRelatedAgentCodeIn] [varchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRoomId] [smallint] NULL CONSTRAINT [DF__eSMS__wRoomId__5C8FDFC4] DEFAULT ((0)),
[wIsSentUpLvl] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF_eSMS_wIsSentUpLvl] DEFAULT ('N'),
[wBatchNo] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAgentLevel] [int] NULL,
[wReferRid] [bigint] NULL,
[wActionDt] [datetime2] NULL,
[wSendType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wArchive] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL DEFAULT ('N')
)
GO
ALTER TABLE [dbo].[eSMS] ADD CONSTRAINT [PK__eSMS__FFEE74511AC9B2C3] PRIMARY KEY CLUSTERED ([RowID])
GO
CREATE NONCLUSTERED INDEX [PI_eSMS03_wCurDateTime] ON [dbo].[eSMS] ([wCurDateTime]) INCLUDE ([RowID], [wLineGrp], [wSendGrp], [wType])
GO
CREATE NONCLUSTERED INDEX [PI_eSMS02] ON [dbo].[eSMS] ([wReferRid])
GO
CREATE NONCLUSTERED INDEX [PI_eSMS01] ON [dbo].[eSMS] ([wType], [wCurDateTime])
GO

CREATE TABLE [dbo].[mSettleItem]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL CONSTRAINT [DF__mSettleIt__wComp__72F28B81] DEFAULT ((0)),
[wItemCode] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mSettleIt__wItem__73E6AFBA] DEFAULT (''),
[wCName] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mSettleIt__wCNam__74DAD3F3] DEFAULT (''),
[wEName] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mSettleIt__wENam__75CEF82C] DEFAULT (''),
[wItemSign] [smallint] NOT NULL CONSTRAINT [DF__mSettleIt__wItem__76C31C65] DEFAULT ((0)),
[wNeedSetting] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mSettleIt__wNeed__77B7409E] DEFAULT (''),
[wNeedChipType] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mSettleIt__wNeed__78AB64D7] DEFAULT (''),
[wNeedRollType] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mSettleIt__wNeed__799F8910] DEFAULT (''),
[wType] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mSettleIt__wType__7A93AD49] DEFAULT (''),
[wGroup] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mSettleIt__wStat__7B87D182] DEFAULT ('A'),
[wTerminateDate] [date] NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__mSettleIt__wUpdD__7C7BF5BB] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mSettleItem] ADD CONSTRAINT [PK__mSettleItem__173876EA] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

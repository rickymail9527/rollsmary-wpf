CREATE TABLE [dbo].[mSettleItem]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL CONSTRAINT [DF__mSettleIt__wComp__182C9B23] DEFAULT ((0)),
[wItemCode] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mSettleIt__wItem__1920BF5C] DEFAULT (''),
[wCName] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mSettleIt__wCNam__1A14E395] DEFAULT (''),
[wEName] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mSettleIt__wENam__1B0907CE] DEFAULT (''),
[wItemSign] [smallint] NOT NULL CONSTRAINT [DF__mSettleIt__wItem__1BFD2C07] DEFAULT ((0)),
[wNeedSetting] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mSettleIt__wNeed__1CF15040] DEFAULT (''),
[wNeedChipType] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mSettleIt__wNeed__1DE57479] DEFAULT (''),
[wNeedRollType] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mSettleIt__wNeed__1ED998B2] DEFAULT (''),
[wType] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mSettleIt__wType__1FCDBCEB] DEFAULT (''),
[wGroup] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mSettleIt__wStat__20C1E124] DEFAULT ('A'),
[wTerminateDate] [date] NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__mSettleIt__wUpdD__7BDB408F] DEFAULT ([dbo].[fnUTC8Now]())
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[mSettleItem] ADD CONSTRAINT [PK__mSettleItem__173876EA] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO

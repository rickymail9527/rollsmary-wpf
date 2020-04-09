CREATE TABLE [dbo].[mCounterItem]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL CONSTRAINT [DF__mCounterI__wComp__02D3ED8F] DEFAULT ((0)),
[wItemCode] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mCounterI__wItem__03C811C8] DEFAULT (''),
[wCName] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mCounterI__wCNam__04BC3601] DEFAULT (''),
[wEName] [nvarchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mCounterI__wENam__05B05A3A] DEFAULT (''),
[wIsChipType] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mCounterI__wIsCh__06A47E73] DEFAULT ('Y'),
[wItemType] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mCounterI__wItem__0798A2AC] DEFAULT (''),
[wNeedInputDetail] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mCounterI__wNeed__088CC6E5] DEFAULT ('N'),
[wReferTable] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mCounterI__wRefe__0980EB1E] DEFAULT (''),
[wGroupNo] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mCounterI__wGrou__0A750F57] DEFAULT (''),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mCounterI__wStat__0B693390] DEFAULT ('A'),
[wTerminateDate] [date] NULL,
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__mCounterI__wUpdD__0C5D57C9] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mCounterItem] ADD CONSTRAINT [PK__mCounterItem__22AA2996] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

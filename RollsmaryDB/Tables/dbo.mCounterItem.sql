CREATE TABLE [dbo].[mCounterItem]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL CONSTRAINT [DF__mCounterI__wComp__239E4DCF] DEFAULT ((0)),
[wItemCode] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mCounterI__wItem__24927208] DEFAULT (''),
[wCName] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mCounterI__wCNam__25869641] DEFAULT (''),
[wEName] [nvarchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mCounterI__wENam__267ABA7A] DEFAULT (''),
[wIsChipType] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mCounterI__wIsCh__276EDEB3] DEFAULT ('Y'),
[wItemType] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mCounterI__wItem__286302EC] DEFAULT (''),
[wNeedInputDetail] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mCounterI__wNeed__29572725] DEFAULT ('N'),
[wReferTable] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mCounterI__wRefe__2A4B4B5E] DEFAULT (''),
[wGroupNo] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mCounterI__wGrou__2B3F6F97] DEFAULT (''),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mCounterI__wStat__2C3393D0] DEFAULT ('A'),
[wTerminateDate] [date] NULL,
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__mCounterI__wUpdD__5D8BC399] DEFAULT ([dbo].[fnUTC8Now]())
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[mCounterItem] ADD CONSTRAINT [PK__mCounterItem__22AA2996] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO

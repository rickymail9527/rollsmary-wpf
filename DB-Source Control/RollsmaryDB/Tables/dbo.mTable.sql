CREATE TABLE [dbo].[mTable]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mTable_wCageCodeIn] DEFAULT (''),
[wTableCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRoomCName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mTable__wRoomCNa__4E5603AF] DEFAULT (''),
[wRoomEName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mTable__wRoomENa__4F4A27E8] DEFAULT (''),
[wTableCName] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wTableEName] [nvarchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRemark] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF_mTable_wStatus] DEFAULT ('O'),
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__mTable__wUpdDt__0B1D841F] DEFAULT ([dbo].[fnUTC8Now]()),
[wGameRid] [bigint] NOT NULL CONSTRAINT [DF__mTable__wGameRid__0EC659D6] DEFAULT ((1)),
[wMinAmt] [numeric] (18, 4) NULL,
[wOccupiedRoom] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mTable_wOccupiedRoom] DEFAULT ('N'),
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF_mTable_wCurrCode] DEFAULT ('')
)
GO
ALTER TABLE [dbo].[mTable] ADD CONSTRAINT [PK_mTable] PRIMARY KEY CLUSTERED  ([RowID])
GO
CREATE NONCLUSTERED INDEX [PI_mTable_01] ON [dbo].[mTable] ([wTableCodeIn]) INCLUDE ([wGameRid], [wRoomCName], [wTableCName])
GO

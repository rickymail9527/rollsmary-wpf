CREATE TABLE [dbo].[mTable]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL,
[wTableCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRoomCName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mTable__wRoomCNa__42CE7713] DEFAULT (''),
[wRoomEName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mTable__wRoomENa__43C29B4C] DEFAULT (''),
[wTableCName] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wTableEName] [nvarchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRemark] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mTable__wStatus__44B6BF85] DEFAULT ('O'),
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__mTable__wUpdDt__45AAE3BE] DEFAULT ([dbo].[fnUTC8Now]()),
[wGameRid] [bigint] NOT NULL CONSTRAINT [DF__mTable__wGameRid__0EC659D6] DEFAULT ((1)),
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mTable_wCageCodeIn] DEFAULT ('')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mTable] ADD CONSTRAINT [PK_mTable] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_mTable_01] ON [dbo].[mTable] ([wTableCodeIn]) INCLUDE ([wGameRid], [wRoomCName], [wTableCName]) ON [OLTP_DFG]
GO

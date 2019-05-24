CREATE TABLE [dbo].[mGift]
(
[RowID] [bigint] NOT NULL,
[wName] [nvarchar] (60) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF__mGift__wCurDateT__33647856] DEFAULT ([dbo].[fnUTC8Now]()),
[wValue] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__mGift__wValue__317C2FE4] DEFAULT ((0)),
[wGiftType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mGift_wStatus] DEFAULT ('A'),
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__mGift__wUpdDt__3270541D] DEFAULT ([dbo].[fnUTC8Now]())
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[mGift] ADD CONSTRAINT [PK_mGift] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
EXEC sp_addextendedproperty N'MS_Description', N'POINTS | ITEM | CASH', 'SCHEMA', N'dbo', 'TABLE', N'mGift', 'COLUMN', N'wGiftType'
GO
EXEC sp_addextendedproperty N'MS_Description', N'A | T', 'SCHEMA', N'dbo', 'TABLE', N'mGift', 'COLUMN', N'wStatus'
GO

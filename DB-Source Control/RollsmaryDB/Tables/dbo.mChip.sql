CREATE TABLE [dbo].[mChip]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL CONSTRAINT [DF__mChip__wCompNo__38996AB5] DEFAULT ((0)),
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mChip__wCageCode__398D8EEE] DEFAULT (''),
[wChipCode] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mChip__wChipCode__3A81B327] DEFAULT (''),
[wCName] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mChip__wCName__3B75D760] DEFAULT (''),
[wEName] [nvarchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mChip__wEName__3C69FB99] DEFAULT (''),
[wStatus] [char] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mChip__wStatus__3D5E1FD2] DEFAULT ('A'),
[wTerminateDate] [date] NULL,
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__mChip__wUpdDt__3E131840] DEFAULT ([dbo].[fnUTC8Now]()),
[wCurrCodeRelate] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSecretPlayGrpChip] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wChipType] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRollingRounding] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_mChip_wRollingRounding] DEFAULT ('0')
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[mChip] ADD CONSTRAINT [PK__mChip__37A5467C] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
EXEC sp_addextendedproperty N'MS_Description', N'Rolling Rounding , 不同場不同貨幣轉碼限制', 'SCHEMA', N'dbo', 'TABLE', N'mChip', 'COLUMN', N'wRollingRounding'
GO

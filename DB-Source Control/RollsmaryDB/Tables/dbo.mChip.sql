CREATE TABLE [dbo].[mChip]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL CONSTRAINT [DF__mChip__wCompNo__2E086457] DEFAULT ((0)),
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mChip__wCageCode__2EFC8890] DEFAULT (''),
[wChipCode] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mChip__wChipCode__2FF0ACC9] DEFAULT (''),
[wCName] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mChip__wCName__30E4D102] DEFAULT (''),
[wEName] [nvarchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mChip__wEName__31D8F53B] DEFAULT (''),
[wStatus] [char] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mChip__wStatus__32CD1974] DEFAULT ('A'),
[wTerminateDate] [date] NULL,
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__mChip__wUpdDt__33C13DAD] DEFAULT ([dbo].[fnUTC8Now]()),
[wCurrCodeRelate] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSecretPlayGrpChip] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wChipType] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRollingRounding] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_mChip_wRollingRounding] DEFAULT ('0')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mChip] ADD CONSTRAINT [PK__mChip__37A5467C] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

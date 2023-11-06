CREATE TABLE [dbo].[mCage_bk]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL CONSTRAINT [DF__mCage_bk__wCompNo__3F9B6DFF] DEFAULT ((0)),
[wCageCode] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mCage_bk__wCageCode__408F9238] DEFAULT (''),
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCName] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mCage_bk__wCName__4277DAAA] DEFAULT (''),
[wEName] [nvarchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mCage_bk__wEName__436BFEE3] DEFAULT (''),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mCage_bk__wStatus__4460231C] DEFAULT ('A'),
[wTerminateDate] [date] NULL,
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL DEFAULT ([dbo].[fnUTC8Now]()),
[wShortName] [nvarchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mCage_bk_wShortName] DEFAULT ('')
)
GO
ALTER TABLE [dbo].[mCage_bk] ADD CONSTRAINT [PK__mCage_bk__3EA749C6] PRIMARY KEY CLUSTERED ([RowID])
GO

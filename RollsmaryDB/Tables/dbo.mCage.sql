CREATE TABLE [dbo].[mCage]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL CONSTRAINT [DF__mCage__wCompNo__3F9B6DFF] DEFAULT ((0)),
[wCageCode] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mCage__wCageCode__408F9238] DEFAULT (''),
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCName] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mCage__wCName__4277DAAA] DEFAULT (''),
[wEName] [nvarchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mCage__wEName__436BFEE3] DEFAULT (''),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mCage__wStatus__4460231C] DEFAULT ('A'),
[wTerminateDate] [date] NULL,
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__mCage__wUpdDt__37661AB1] DEFAULT ([dbo].[fnUTC8Now]()),
[wShortName] [nvarchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mCage_wShortName] DEFAULT ('')
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[mCage] ADD CONSTRAINT [PK__mCage__3EA749C6] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO

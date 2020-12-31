CREATE TABLE [dbo].[mCage]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL CONSTRAINT [DF__mCage__wCompNo__7410CCEC] DEFAULT ((0)),
[wCageCode] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mCage__wCageCode__7504F125] DEFAULT (''),
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCName] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mCage__wCName__75F9155E] DEFAULT (''),
[wEName] [nvarchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mCage__wEName__76ED3997] DEFAULT (''),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mCage__wStatus__77E15DD0] DEFAULT ('A'),
[wTerminateDate] [date] NULL,
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__mCage__wUpdDt__78D58209] DEFAULT ([dbo].[fnUTC8Now]()),
[wShortName] [nvarchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mCage_wShortName] DEFAULT ('')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mCage] ADD CONSTRAINT [PK__mCage__3EA749C6] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

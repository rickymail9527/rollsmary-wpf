CREATE TABLE [dbo].[mRollType]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL CONSTRAINT [DF__mRollType__wComp__6754599E] DEFAULT ((0)),
[wRollTypeCode] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mRollType__wRollTypeCode] DEFAULT (''),
[wCName] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mRollType__wCNam__693CA210] DEFAULT (''),
[wEName] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mRollType__wENam__6A30C649] DEFAULT (''),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mRollType__wStat__6B24EA82] DEFAULT (''),
[wMain] [smallint] NULL CONSTRAINT [DF__mRollType__wMain__0D1184E0] DEFAULT ((0)),
[wTerminateDate] [date] NULL,
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[mRollType] ADD CONSTRAINT [PK__mRollType__66603565] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO

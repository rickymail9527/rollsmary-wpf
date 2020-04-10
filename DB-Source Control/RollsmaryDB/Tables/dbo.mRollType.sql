CREATE TABLE [dbo].[mRollType]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL CONSTRAINT [DF__mRollType__wComp__6B316E28] DEFAULT ((0)),
[wRollTypeCode] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mRollType__wRollTypeCode] DEFAULT (''),
[wCName] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mRollType__wCNam__6D19B69A] DEFAULT (''),
[wEName] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mRollType__wENam__6E0DDAD3] DEFAULT (''),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mRollType__wStat__6F01FF0C] DEFAULT (''),
[wMain] [smallint] NULL CONSTRAINT [DF__mRollType__wMain__6FF62345] DEFAULT ((0)),
[wTerminateDate] [date] NULL,
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mRollType] ADD CONSTRAINT [PK__mRollType__66603565] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

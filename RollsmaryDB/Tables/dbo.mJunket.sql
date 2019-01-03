CREATE TABLE [dbo].[mJunket]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL,
[wJunketCode] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mJunket__wJunket__433956BE] DEFAULT (''),
[wCName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mJunket__wCName__442D7AF7] DEFAULT (''),
[wEName] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mJunket__wEName__45219F30] DEFAULT (''),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mJunket__wStatus__4615C369] DEFAULT ('A'),
[wUpdBy] [bigint] NOT NULL CONSTRAINT [DF__mJunket__wUpdBy__4709E7A2] DEFAULT ((0)),
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__mJunket__wUpdDt__47FE0BDB] DEFAULT ([dbo].[fnUTC8Now]())
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[mJunket] ADD CONSTRAINT [PK__mJunket__FFEE7451E4E6A037] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO

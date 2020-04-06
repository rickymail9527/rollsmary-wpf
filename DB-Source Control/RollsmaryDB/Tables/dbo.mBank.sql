CREATE TABLE [dbo].[mBank]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL CONSTRAINT [DF__mBank__wCompNo__412EB0B6] DEFAULT ((0)),
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mBank__wCageCode__4222D4EF] DEFAULT (''),
[wBankCode] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mBank__wBankCode__4316F928] DEFAULT (''),
[wCName] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mBank__wCName__440B1D61] DEFAULT (''),
[wEName] [nvarchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mBank__wEName__44FF419A] DEFAULT (''),
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__mBank__wUpdDt__2CE88C3E] DEFAULT ([dbo].[fnUTC8Now]())
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[mBank] ADD CONSTRAINT [PK__mBank__403A8C7D] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO

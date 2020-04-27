CREATE TABLE [dbo].[mBank]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL CONSTRAINT [DF__mBank__wCompNo__20645076] DEFAULT ((0)),
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mBank__wCageCode__215874AF] DEFAULT (''),
[wBankCode] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mBank__wBankCode__224C98E8] DEFAULT (''),
[wCName] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mBank__wCName__2340BD21] DEFAULT (''),
[wEName] [nvarchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mBank__wEName__2434E15A] DEFAULT (''),
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__mBank__wUpdDt__25290593] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mBank] ADD CONSTRAINT [PK__mBank__403A8C7D] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

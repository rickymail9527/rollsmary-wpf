CREATE TABLE [dbo].[mJunket]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL,
[wJunketCode] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mJunket__wJunket__21A358C9] DEFAULT (''),
[wCName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mJunket__wCName__22977D02] DEFAULT (''),
[wEName] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mJunket__wEName__238BA13B] DEFAULT (''),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mJunket__wStatus__247FC574] DEFAULT ('A'),
[wUpdBy] [bigint] NOT NULL CONSTRAINT [DF__mJunket__wUpdBy__2573E9AD] DEFAULT ((0)),
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__mJunket__wUpdDt__26680DE6] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mJunket] ADD CONSTRAINT [PK__mJunket__FFEE7451B6E06F43] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

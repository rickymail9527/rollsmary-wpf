CREATE TABLE [dbo].[PokerAppVersion]
(
[RowID] [bigint] NOT NULL,
[AppName] [varchar] (24) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Version] [varchar] (24) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[DownloadPath] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[UpdBy] [bigint] NOT NULL,
[UpdDT] [datetime2] NOT NULL,
[CrtBy] [bigint] NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[PokerAppVersion] ADD CONSTRAINT [PK_PokerAppVersion] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

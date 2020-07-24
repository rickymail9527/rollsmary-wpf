CREATE TABLE [dbo].[mIIS]
(
[RowID] [bigint] NOT NULL,
[wAddress] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wHQ] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wMaster] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSlave] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wIsOnline] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wLastCheckDateTime] [datetime2] NOT NULL,
[wLastOfflineDateTime] [datetime2] NULL,
[wSignalRURL] [nvarchar] (3000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mIIS] ADD CONSTRAINT [PK_mIIS] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

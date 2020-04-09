CREATE TABLE [dbo].[eQNData]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wCompNo] [int] NOT NULL,
[wUsrId] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wMachineName] [varchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wPushData] [varchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wUpdDt] [datetime2] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eQNData] ADD CONSTRAINT [PK_eQNData] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

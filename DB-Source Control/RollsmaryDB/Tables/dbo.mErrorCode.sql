CREATE TABLE [dbo].[mErrorCode]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wErrCode] [varchar] (8) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wGroup] [int] NOT NULL,
[wPage] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCode] [int] NOT NULL,
[wMsg] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCheckingDesc] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mErrorCode] ADD CONSTRAINT [PK_mErrorCode] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'1 | 0000 | 000 == wType | wGroup | wCode ', 'SCHEMA', N'dbo', 'TABLE', N'mErrorCode', 'COLUMN', N'wErrCode'
GO

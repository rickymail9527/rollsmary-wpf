CREATE TABLE [dbo].[mQuickTranLog]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wQuickTranID] [bigint] NOT NULL,
[wDetail] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wUpdDt] [datetime] NULL,
[wStatusCode] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCompNo] [int] NULL,
[wUsrID] [bigint] NULL,
[wDeviceID] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mQuickTranLog] ADD CONSTRAINT [PK__mQuickTr__FFEE745153246876] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

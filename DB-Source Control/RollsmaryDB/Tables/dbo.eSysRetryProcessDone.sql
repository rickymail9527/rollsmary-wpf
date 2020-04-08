CREATE TABLE [dbo].[eSysRetryProcessDone]
(
[wCurDateTime] [datetime2] NOT NULL,
[wType] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wProcessName] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wState] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wTranNo] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRefNo] [varchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wQueryStr] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wPostData] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wResponse] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wFailCnt] [int] NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wUpdDt] [datetime2] NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eSysRetryProcessDone] ADD CONSTRAINT [PK_eSysRetryProcessDone] PRIMARY KEY NONCLUSTERED  ([wCurDateTime], [wType]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE CLUSTERED INDEX [CI_Type_ProcessName] ON [dbo].[eSysRetryProcessDone] ([wType], [wProcessName], [wCurDateTime]) ON [OLTP_DFG]
GO

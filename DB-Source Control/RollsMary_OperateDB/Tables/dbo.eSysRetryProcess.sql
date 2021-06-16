CREATE TABLE [dbo].[eSysRetryProcess]
(
[RowID] [bigint] NOT NULL,
[wCurDateTime] [datetime2] NULL,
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
) ON [OLTP_DFG] TEXTIMAGE_ON [PRIMARY]
GO
ALTER TABLE [dbo].[eSysRetryProcess] ADD CONSTRAINT [PK_eSysRetryProcess] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

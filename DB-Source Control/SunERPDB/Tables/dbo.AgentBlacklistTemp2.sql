CREATE TABLE [dbo].[AgentBlacklistTemp2]
(
[CusEName] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[CusCName] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Sex] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[BirthDate] [datetime] NULL,
[IDType] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[IDNo] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[ervi] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[CurDate] [datetime] NULL,
[BatchNo] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[StartDate] [datetime] NULL,
[EndDate] [datetime] NULL,
[Remark] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Remark2] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[CheckType] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[RowID] [bigint] NULL,
[IndexNo] [int] NOT NULL IDENTITY(1, 1)
) ON [OLTP_DFG]
GO

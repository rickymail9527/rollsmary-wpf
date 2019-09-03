CREATE TABLE [dbo].[eSPExecutionLog]
(
[RowID] [bigint] NOT NULL IDENTITY(10000001, 1),
[wReferRid] [bigint] NULL,
[wGuid] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wExecDateTime] [datetime2] NOT NULL,
[wSPName] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRemark] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wUpdBy] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wUpdDt] [datetime2] NOT NULL
) ON [OLTP_DFG]
GO

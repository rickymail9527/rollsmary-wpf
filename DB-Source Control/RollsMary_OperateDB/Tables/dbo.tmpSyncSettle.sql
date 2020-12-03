CREATE TABLE [dbo].[tmpSyncSettle]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wOperateTranRID] [bigint] NOT NULL,
[wIsSync] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wIsSettled] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCreateDate] [datetime] NOT NULL CONSTRAINT [DF__tmpSyncSe__wCrea__4CF5691D] DEFAULT (getdate()),
[wSyncDate] [datetime] NULL,
[wSettledDate] [datetime] NULL,
[wRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wIsSectionReady] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wUpdSectionDate] [datetime] NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[tmpSyncSettle] ADD CONSTRAINT [PK_tmpSyncSettle] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

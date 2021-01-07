CREATE TABLE [dbo].[eCustWinLossTableStaff]
(
[RowID] [bigint] NOT NULL,
[wTableRID] [bigint] NULL,
[wFollowBy] [bigint] NOT NULL,
[wStartDt] [datetime2] NOT NULL,
[wEndDt] [datetime2] NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wUpdDt] [datetime2] NULL,
[wAuthBy] [bigint] NULL,
[wRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eCustWinLossTableStaff] ADD CONSTRAINT [PK__eCustWin__FFEE745110D5269E] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

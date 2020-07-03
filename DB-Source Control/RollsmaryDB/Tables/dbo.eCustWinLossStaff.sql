CREATE TABLE [dbo].[eCustWinLossStaff]
(
[RowID] [bigint] NOT NULL,
[wCustWinLossTranRID] [bigint] NULL,
[wOperateTranDtlRID] [bigint] NULL,
[wFollowBy] [bigint] NOT NULL,
[wStartDt] [datetime2] NOT NULL CONSTRAINT [DF__eCustWinL__wStar__082E6AE0] DEFAULT ([dbo].[fnUTC8Now]()),
[wEndDt] [datetime2] NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eCustWinL__wStat__7C3D9547] DEFAULT ('O'),
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__eCustWinL__wUpdD__0A16B352] DEFAULT ([dbo].[fnUTC8Now]()),
[wAuthBy] [bigint] NULL,
[wRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eCustWinLossStaff] ADD CONSTRAINT [PK__eCustWin__FFEE74518CF25B2A] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_eCustWinLossStaff_01] ON [dbo].[eCustWinLossStaff] ([wCustWinLossTranRID], [wStatus]) ON [OLTP_IFG]
GO

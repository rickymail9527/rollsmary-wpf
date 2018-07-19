CREATE TABLE [dbo].[eCustWinLossStaff]
(
[RowID] [bigint] NOT NULL,
[wCustWinLossTranRID] [bigint] NULL,
[wOperateTranDtlRID] [bigint] NULL,
[wFollowBy] [bigint] NOT NULL,
[wStartDt] [datetime2] NOT NULL CONSTRAINT [DF__eCustWinL__wStar__7B49710E] DEFAULT ([dbo].[fnUTC8Now]()),
[wEndDt] [datetime2] NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eCustWinL__wStat__7C3D9547] DEFAULT ('O'),
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__eCustWinL__wUpdD__7D31B980] DEFAULT ([dbo].[fnUTC8Now]()),
[wAuthBy] [bigint] NULL,
[wRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[eCustWinLossStaff] ADD CONSTRAINT [PK__eCustWin__FFEE7451A32D5EE7] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [PI_eCustWinLossStaff_01] ON [dbo].[eCustWinLossStaff] ([wCustWinLossTranRID], [wStatus]) ON [OLTP_IFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'''P'' = pending, ''E'' = Cut Shift pending, ''O'' = Open, ''S'' = Shift Open, ''C'' = Close, ''D'' = Delete', 'SCHEMA', N'dbo', 'TABLE', N'eCustWinLossStaff', 'COLUMN', N'wStatus'
GO

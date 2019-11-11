CREATE TABLE [dbo].[eCustWinLossDtl_Draft]
(
[RowID] [bigint] NOT NULL,
[wCustWinLossTranRID] [bigint] NOT NULL,
[wWinLoss] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eCustWinLossDtl_IPad_wWinLoss] DEFAULT ((0)),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eCustWinLossDtl_IPad_wStatus] DEFAULT ('O'),
[wEndTime] [datetime2] NULL,
[wRemark] [nvarchar] (400) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eCustWinLossDtl_IPad_wRemark] DEFAULT (''),
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wCapitalRemark_IPad] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eCustWinLossDtl_Draft_wCapitalRemark_IPad] DEFAULT (''),
[wLeaveRemark_IPad] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eCustWinLossDtl_Draft_wLeaveRemark_IPad] DEFAULT (''),
[wTableAmt_IPad] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eCustWinLossDtl_Draft_wTableAmt_IPad] DEFAULT ((0))
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eCustWinLossDtl_Draft] ADD CONSTRAINT [PK_eCustWinLossDtl_IPad] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_eCustWinLossDtl_Draft_02] ON [dbo].[eCustWinLossDtl_Draft] ([wCustWinLossTranRID]) INCLUDE ([wEndTime], [wRemark], [wStatus], [wWinLoss]) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eCustWinLossDtl_Draft_01] ON [dbo].[eCustWinLossDtl_Draft] ([wCustWinLossTranRID]) INCLUDE ([wEndTime], [wRemark], [wStatus], [wTableAmt_IPad], [wWinLoss]) ON [OLTP_IFG]
GO

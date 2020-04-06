CREATE TABLE [dbo].[eGroupMarkerSettle]
(
[RowID] [bigint] NOT NULL,
[wCurDateTime] [datetime2] NOT NULL,
[wYearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wLocationGrp] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRolling] [numeric] (18, 4) NOT NULL,
[wWinLoss] [numeric] (18, 4) NOT NULL,
[wTips] [numeric] (18, 4) NOT NULL,
[wSettleAmount] [numeric] (18, 4) NOT NULL,
[wCompSettleAmt] [numeric] (18, 4) NOT NULL,
[wGrpSettleAmt] [numeric] (18, 4) NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wGuid] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRollBackGuid] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eGroupMarkerSettle_wRollBackGuid] DEFAULT (''),
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wAuthBy] [bigint] NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eGroupMarkerSettle] ADD CONSTRAINT [PK_eGroupMarkerSettle] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_eGroupMarkerSettle01] ON [dbo].[eGroupMarkerSettle] ([wStatus], [wYearMth], [wLocationGrp], [wAgentCodeIn], [wCurrCode]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO

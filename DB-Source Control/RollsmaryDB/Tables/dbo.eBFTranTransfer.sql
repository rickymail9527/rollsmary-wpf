CREATE TABLE [dbo].[eBFTranTransfer]
(
[RowID] [bigint] NOT NULL,
[wGuid] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wLocation] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eBFTranTr__wLoca__3580FF9B] DEFAULT (''),
[wLocationGrp] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wFrAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eBFTranTr__wFrAg__367523D4] DEFAULT (''),
[wToAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eBFTranTr__wToAg__3769480D] DEFAULT (''),
[wTotalAmt] [numeric] (18, 4) NULL CONSTRAINT [DF__eBFTranTr__wTota__385D6C46] DEFAULT ((0)),
[wPeriodCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eBFTranTr__wCurr__3951907F] DEFAULT (''),
[wIsShare] [bit] NULL CONSTRAINT [DF__eBFTranTr__wIsSh__3A45B4B8] DEFAULT ((0)),
[wPointType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRemark] [nvarchar] (150) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF__eBFTranTr__wCurD__3B39D8F1] DEFAULT ([dbo].[fnUTC8Now]()),
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__eBFTranTr__wUpdD__3C2DFD2A] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eBFTranTransfer] ADD CONSTRAINT [PK_eBFTranTransfer] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

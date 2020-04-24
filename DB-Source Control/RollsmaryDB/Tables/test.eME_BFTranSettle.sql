CREATE TABLE [test].[eME_BFTranSettle]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wKey] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCompNo] [int] NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wBFRID] [bigint] NULL,
[wSettleRID] [bigint] NULL,
[wAmount] [numeric] (18, 4) NULL,
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__eBFTranSe__wUpdD__2F37221B] DEFAULT ([dbo].[fnUTC8Now]()),
[wSettleInstantTranNo] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wFxRate] [numeric] (12, 6) NULL,
[wAmountHKD] [numeric] (18, 4) NULL,
[wGuid] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [test].[eME_BFTranSettle] ADD CONSTRAINT [PK_eBFTranSettle_ME] PRIMARY KEY NONCLUSTERED  ([RowID], [wKey]) ON [OLTP_DFG]
GO

CREATE TABLE [test].[eME_BFDrinkList]
(
[wKey] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRID] [bigint] NOT NULL,
[wType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wBFDrinkRID] [bigint] NULL,
[wCompNo] [int] NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wFxRate] [numeric] (12, 6) NULL CONSTRAINT [DF__eME_BFDri__wFxRa__618D97BE] DEFAULT ((0)),
[wYearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wExpirePeriod] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wBFDrinkShare] [numeric] (18, 4) NULL CONSTRAINT [DF__eME_BFDri__wBFDr__6281BBF7] DEFAULT ((0)),
[wBFDrinkNonShare] [numeric] (18, 4) NULL CONSTRAINT [DF__eME_BFDri__wBFDr__6375E030] DEFAULT ((0)),
[wBFDrinkShareSettle] [numeric] (18, 4) NULL CONSTRAINT [DF__eME_BFDri__wBFDr__646A0469] DEFAULT ((0)),
[wBFDrinkNonShareSettle] [numeric] (18, 4) NULL CONSTRAINT [DF__eME_BFDri__wBFDr__655E28A2] DEFAULT ((0)),
[wBFDRinkShareToCash] [numeric] (18, 4) NULL CONSTRAINT [DF__eME_BFDri__wBFDR__66524CDB] DEFAULT ((0)),
[wBFDRinkShareToCashSettle] [numeric] (18, 4) NULL CONSTRAINT [DF__eME_BFDri__wBFDR__67467114] DEFAULT ((0)),
[wBFDRinkNonShareToCash] [numeric] (18, 4) NULL CONSTRAINT [DF__eME_BFDri__wBFDR__683A954D] DEFAULT ((0)),
[wDrinkGrp] [int] NULL,
[wSettleRID] [bigint] NULL,
[wAllowToDeductCardExp] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wDrinkCurr] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wBFDrinkShare_Org] [numeric] (18, 4) NULL CONSTRAINT [DF__eME_BFDri__wBFDr__692EB986] DEFAULT ((0)),
[wBFDrinkNonShare_Org] [numeric] (18, 4) NULL CONSTRAINT [DF__eME_BFDri__wBFDr__6A22DDBF] DEFAULT ((0)),
[wImportCompNo] [int] NULL,
[wImportCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wLocationGrp] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [test].[eME_BFDrinkList] ADD CONSTRAINT [PK_eME_BFDrinkList] PRIMARY KEY NONCLUSTERED  ([wKey], [wRID]) ON [OLTP_DFG]
GO

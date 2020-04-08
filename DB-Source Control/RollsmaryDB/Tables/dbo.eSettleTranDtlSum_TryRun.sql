CREATE TABLE [dbo].[eSettleTranDtlSum_TryRun]
(
[RowID] [bigint] NOT NULL,
[wSettleTranNo] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wTranType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSettleCompNo] [int] NULL,
[wRollType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wPlayType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wChipCode] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wShowType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRolling] [numeric] (18, 4) NULL CONSTRAINT [DF__eSettleTr__wRoll__11021155] DEFAULT ((0)),
[wComm] [numeric] (18, 4) NULL CONSTRAINT [DF__eSettleTr__wComm__11F6358E] DEFAULT ((0)),
[wPoint] [numeric] (18, 4) NULL CONSTRAINT [DF__eSettleTr__wPoin__12EA59C7] DEFAULT ((0)),
[wSettleCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wFxRate] [numeric] (12, 6) NULL,
[wCustType] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRemark] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCurDateTime] [datetime2] NULL,
[wGuid] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRelateSettleTranNo] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wFxRateType] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF_eSettleTranDtlSum_TryRun_wIsMthInterestRoll] DEFAULT ('M'),
[wExpense] [numeric] (18, 4) NULL,
[wDrinkGrp] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wProcessType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRelateKey] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSettleCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[eSettleTranDtlSum_TryRun] ADD CONSTRAINT [PK_eSettleTranDtlSum_TryRun] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [PI_eSettleTranDtlSum_TryRun_01] ON [dbo].[eSettleTranDtlSum_TryRun] ([wSettleTranNo], [wAgentCodeIn]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO

CREATE TABLE [dbo].[eSettleTranDtlSum]
(
[RowID] [bigint] NOT NULL,
[wSettleTranNo] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wTranType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSettleCompNo] [int] NULL,
[wRollType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wPlayType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wChipCode] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wShowType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRolling] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eSettleTranDtlSum_wRolling] DEFAULT ((0)),
[wComm] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eSettleTranDtlSum_wComm] DEFAULT ((0)),
[wPoint] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eSettleTranDtlSum_wPoint] DEFAULT ((0)),
[wSettleCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wFxRate] [numeric] (12, 6) NOT NULL CONSTRAINT [DF__eSettleTr__wFxRa__04EFA97D] DEFAULT ((1)),
[wCustType] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRemark] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCurDateTime] [datetime2] NULL,
[wGuid] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRelateSettleTranNo] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wFxRateType] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF_eSettleTranDtlSum_wIsMthRate] DEFAULT ('M'),
[wExpense] [numeric] (18, 4) NULL,
[wDrinkGrp] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wProcessType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRelateKey] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSettleCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSettleTranDtlSum_wSettleCageCodeIn] DEFAULT ('')
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[eSettleTranDtlSum] ADD CONSTRAINT [PK_eSettleTranDtlSum] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [PI_eSettleTranDtlSum_02] ON [dbo].[eSettleTranDtlSum] ([wProcessType], [wRelateKey]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eSettleTranDtlSum_03] ON [dbo].[eSettleTranDtlSum] ([wProcessType], [wSettleTranNo], [wAgentCodeIn], [wGuid]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eSettleTranDtlSum_01] ON [dbo].[eSettleTranDtlSum] ([wSettleTranNo], [wAgentCodeIn]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO

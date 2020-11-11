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
[wRolling] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eSettleTr__wRoll__2AE1DEE9] DEFAULT ((0)),
[wComm] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eSettleTr__wComm__2BD60322] DEFAULT ((0)),
[wPoint] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eSettleTr__wPoin__2CCA275B] DEFAULT ((0)),
[wSettleCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wFxRate] [numeric] (12, 6) NOT NULL CONSTRAINT [DF__eSettleTr__wFxRa__2DBE4B94] DEFAULT ((1)),
[wCustType] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRemark] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCurDateTime] [datetime2] NULL,
[wGuid] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRelateSettleTranNo] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wFxRateType] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF_eSettleTranDtlSum_wIsMthRate] DEFAULT ('M'),
[wExpense] [numeric] (18, 4) NULL,
[wDrinkGrp] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wProcessType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRelatekey] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSettleCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSettleTranDtlSum_wSettleCageCodeIn] DEFAULT ('')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eSettleTranDtlSum] ADD CONSTRAINT [PK_eSettleTranDtlSum] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_eSettleTranDtlSum_02] ON [dbo].[eSettleTranDtlSum] ([wProcessType], [wRelatekey]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eSettleTranDtlSum_03] ON [dbo].[eSettleTranDtlSum] ([wProcessType], [wSettleTranNo], [wAgentCodeIn], [wGuid]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eSettleTranDtlSum_01] ON [dbo].[eSettleTranDtlSum] ([wSettleTranNo], [wAgentCodeIn]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO

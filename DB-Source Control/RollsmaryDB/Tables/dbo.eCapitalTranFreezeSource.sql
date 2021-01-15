CREATE TABLE [dbo].[eCapitalTranFreezeSource]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurDateTime] [datetime2] NOT NULL,
[wBatchGuid] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wGuid] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRefRid] [bigint] NOT NULL,
[wRefNo] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wTranType] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAmount] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eCapitalTranFreezeSource__wAmount] DEFAULT ((0)),
[wTotSetAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eCapitalTranFreezeSource__wTotSetAmt] DEFAULT ((0)),
[wSourceType] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRemark] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCurrCode_Org] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wFxRate] [numeric] (12, 6) NULL,
[wCompNo_Org] [int] NULL,
[wCageCodeIn_Org] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAgentCodeIn_Org] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAmount_Org] [numeric] (18, 4) NULL CONSTRAINT [DF_eCapitalTranFreezeSource_wAmount_Org] DEFAULT ((0)),
[wSettleRid] [bigint] NULL,
[wTotSetAmt_Org] [numeric] (18, 4) NULL CONSTRAINT [DF_eCapitalTranFreezeSource_wTotSetAmt_Org] DEFAULT ((0)),
[wRollingXML] [nvarchar] (4000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eCapitalTranFreezeSource_wRollingXML] DEFAULT (''),
[wTransferXML] [nvarchar] (4000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eCapitalTranFreezeSource_wTransferXML] DEFAULT ('')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eCapitalTranFreezeSource] ADD CONSTRAINT [PK_eCapitalTranFreezeSource] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_eCapitalTranFreezeSource_01] ON [dbo].[eCapitalTranFreezeSource] ([wBatchGuid], [wGuid], [wRefRid], [wRefNo], [wType], [wTranType], [wStatus]) INCLUDE ([wAmount], [wAmount_Org], [wCurrCode], [wCurrCode_Org], [wSourceType], [wTotSetAmt], [wTotSetAmt_Org]) ON [OLTP_DFG]
GO

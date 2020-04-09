CREATE TABLE [dbo].[eRollingCentreDtl]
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
[wAmount] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eRollingC__wAmou__7AC42533] DEFAULT ((0)),
[wTotSetAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eRollingC__wTotS__7BB8496C] DEFAULT ((0)),
[wSourceType] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRemark] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCurrCode_Org] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wFxRate] [numeric] (12, 6) NULL,
[wCompNo_Org] [int] NULL,
[wCageCodeIn_Org] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAgentCodeIn_Org] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAmount_Org] [numeric] (18, 4) NULL CONSTRAINT [DF_eRollingCentreDtl_wAmount_Org] DEFAULT ((0)),
[wSettleRid] [bigint] NULL,
[wTotSetAmt_Org] [numeric] (18, 4) NULL CONSTRAINT [DF_eRollingCentreDtl_wTotSetAmt_Org] DEFAULT ((0)),
[wRollingXML] [nvarchar] (4000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eRollingCentreDtl_wRollingXML] DEFAULT (''),
[wTransferXML] [nvarchar] (4000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eRollingCentreDtl_wTransferXML] DEFAULT ('')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eRollingCentreDtl] ADD CONSTRAINT [PK_eRollingCentreDtl] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_eRollingCentreDtl01] ON [dbo].[eRollingCentreDtl] ([wBatchGuid], [wType], [wStatus]) INCLUDE ([wAmount], [wGuid], [wRefNo], [wRefRid], [wSourceType], [wTranType]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eRollingCentreDtl05] ON [dbo].[eRollingCentreDtl] ([wCompNo], [wType], [wStatus]) INCLUDE ([wCageCodeIn], [wRefNo]) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eRollingCentreDtl04] ON [dbo].[eRollingCentreDtl] ([wCurDateTime]) INCLUDE ([wBatchGuid], [wRefNo], [wType]) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eRollingCentreDtl02] ON [dbo].[eRollingCentreDtl] ([wGuid], [wStatus]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eRollingCentreDtl03] ON [dbo].[eRollingCentreDtl] ([wRefNo], [wType]) INCLUDE ([wBatchGuid]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO

CREATE TABLE [dbo].[eOfflineOA]
(
[RowID] [bigint] NOT NULL,
[wOARefNo] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eOfflineOA_wOARefNo] DEFAULT (''),
[wCompNo] [int] NOT NULL CONSTRAINT [DF_eOfflineOA_wCompNo] DEFAULT ((0)),
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eOfflineOA_wCageCodeIn] DEFAULT (''),
[wTranType] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eOfflineOA_wTranType] DEFAULT (''),
[wIOUType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eOfflineOA_wIOUType] DEFAULT (''),
[wDate] [date] NOT NULL,
[wCurDateTime] [datetime2] NOT NULL,
[wShift] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eOfflineOA_wShift] DEFAULT (''),
[wRefNo] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eOfflineOA_wRefNo] DEFAULT (''),
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eOfflineOA_wCurrCode] DEFAULT (''),
[wAmount] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eOfflineOA_wAmount] DEFAULT ((0)),
[wPenaltyRtnAmount] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eOfflineOA_wToSetAmt] DEFAULT ((0)),
[wReturnType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eOfflineOA_wReturnType] DEFAULT (''),
[wPeriodCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eOfflineOA_wPeriodCodeIn] DEFAULT (''),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eOfflineOA_wStatus] DEFAULT (''),
[wRollSource] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eOfflineOA_wRollSource] DEFAULT (''),
[wUpdBy] [bigint] NOT NULL CONSTRAINT [DF_eOfflineOA_wUpdBy] DEFAULT ((0)),
[wUpdDt] [datetime2] NOT NULL,
[wBatchID] [bigint] NOT NULL CONSTRAINT [DF_eOfflineOA_wBatchID] DEFAULT ((0))
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eOfflineOA] ADD CONSTRAINT [PK_eOfflineOA] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_eOfflineOA01] ON [dbo].[eOfflineOA] ([wOARefNo]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eOfflineOA02] ON [dbo].[eOfflineOA] ([wRefNo]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO

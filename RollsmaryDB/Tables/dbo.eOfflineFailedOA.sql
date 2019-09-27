CREATE TABLE [dbo].[eOfflineFailedOA]
(
[RowID] [bigint] NOT NULL,
[wOARefNo] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eOfflineFailedOA_wOARefNo] DEFAULT (''),
[wCompNo] [int] NOT NULL CONSTRAINT [DF_eOfflineFailedOA_wCompNo] DEFAULT ((0)),
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eOfflineFailedOA_wCageCodeIn] DEFAULT (''),
[wTranType] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eOfflineFailedOA_wTranType] DEFAULT (''),
[wIOUType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eOfflineFailedOA_wIOUType] DEFAULT (''),
[wDate] [date] NOT NULL,
[wCurDateTime] [datetime2] NOT NULL,
[wShift] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eOfflineFailedOA_wShift] DEFAULT (''),
[wRefNo] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eOfflineFailedOA_wRefNo] DEFAULT (''),
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eOfflineFailedOA_wCurrCode] DEFAULT (''),
[wAmount] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eOfflineFailedOA_wAmount] DEFAULT ((0)),
[wPenaltyRtnAmount] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eOfflineFailedOA_wToSetAmt] DEFAULT ((0)),
[wReturnType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eOfflineFailedOA_wReturnType] DEFAULT (''),
[wPeriodCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eOfflineFailedOA_wPeriodCodeIn] DEFAULT (''),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eOfflineFailedOA_wStatus] DEFAULT (''),
[wRollSource] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eOfflineFailedOA_wRollSource] DEFAULT (''),
[wUpdBy] [bigint] NOT NULL CONSTRAINT [DF_eOfflineFailedOA_wUpdBy] DEFAULT ((0)),
[wUpdDt] [datetime2] NOT NULL,
[wBatchID] [bigint] NOT NULL CONSTRAINT [DF_eOfflineFailedOA_wBatchID] DEFAULT ((0))
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eOfflineFailedOA] ADD CONSTRAINT [PK_eOfflineFailedOA] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

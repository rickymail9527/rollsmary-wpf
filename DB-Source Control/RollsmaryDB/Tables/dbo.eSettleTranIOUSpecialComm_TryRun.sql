CREATE TABLE [dbo].[eSettleTranIOUSpecialComm_TryRun]
(
[RowID] [bigint] NOT NULL,
[wSettleCompNo] [int] NOT NULL,
[wSettleCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wYearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRecType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wIOURefNo] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRollTypeCode] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRollingAmt] [numeric] (18, 4) NOT NULL,
[wSpecialCommRate] [numeric] (12, 6) NOT NULL,
[wSpecialComm] [numeric] (18, 4) NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wDnAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSettleTranIOUSpecialComm_TryRun_wDnAgentCodeIn] DEFAULT (''),
[wStatus] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSettleTranIOUSpecialComm_TryRun_wStatus] DEFAULT ('O'),
[wSettleCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSettleTranIOUSpecialComm_TryRun_wSettleCurrCode] DEFAULT ('')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eSettleTranIOUSpecialComm_TryRun] ADD CONSTRAINT [PK_eSettleTranIOUSpecialComm_TryRun] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

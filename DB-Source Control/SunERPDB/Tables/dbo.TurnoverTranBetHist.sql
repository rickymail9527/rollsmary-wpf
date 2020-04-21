CREATE TABLE [dbo].[TurnoverTranBetHist]
(
[RowID] [bigint] NOT NULL,
[ImportRID] [bigint] NOT NULL,
[RouteSessionID] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[TranDt] [datetime2] NOT NULL,
[BetAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_TurnoverTranBetHist_BetAmt] DEFAULT ((0)),
[Result] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CrtDt] [datetime2] NOT NULL,
[UpdDt] [datetime2] NOT NULL,
[Status] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[TurnoverTranBetHist] ADD CONSTRAINT [PK_TurnoverTranBetHist] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

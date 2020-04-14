CREATE TABLE [dbo].[TurnoverTran]
(
[RowID] [bigint] NOT NULL,
[RefNo] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CompNo] [int] NOT NULL,
[CageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CageDate] [date] NOT NULL,
[CageYear] [varchar] (4) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CageMonth] [varchar] (4) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[ForeignTranRid] [bigint] NOT NULL,
[ForeignTranDtlRid] [bigint] NOT NULL,
[RouteSessionID] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[TotalAmt] [numeric] (18, 4) NOT NULL,
[WinLossAmt] [numeric] (18, 4) NOT NULL,
[IsInstantSettlement] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_TurnoverTran_IsInstantSettlement] DEFAULT ('N'),
[CrtBy] [bigint] NOT NULL,
[CrtDt] [datetime2] NOT NULL,
[UpdBy] [bigint] NOT NULL,
[UpdDt] [datetime2] NOT NULL,
[Status] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[TurnoverTran] ADD CONSTRAINT [PK_TurnoverTran] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

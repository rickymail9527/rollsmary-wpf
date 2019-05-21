CREATE TABLE [dbo].[eSettleInstantLog]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wCompNo] [int] NOT NULL CONSTRAINT [DF_eSettleInstantLog_wCompNo] DEFAULT ((0)),
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSettleInstantLog_wCageCodeIn] DEFAULT (''),
[wPage] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSettleInstantLog_wPage] DEFAULT (''),
[wDate] [date] NOT NULL,
[wCurDateTime] [datetime2] NOT NULL,
[wShift] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSettleInstantLog_wShift] DEFAULT (''),
[wYearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSettleInstantLog_wYearMth] DEFAULT (''),
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSettleInstantLog_wAgentCodeIn] DEFAULT (''),
[wLineGrp] [nvarchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSettleType] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSettleInstantLog_wSettleType] DEFAULT (''),
[wHavePoint] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSettleInstantLog_wHavePoint] DEFAULT ('N'),
[wShowType] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSettleInstantLog_wShowType] DEFAULT (''),
[wCreateRec] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSettleInstantLog_wCreateRec] DEFAULT (''),
[wMode] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSettleInstantLog_wMode] DEFAULT (''),
[wSettleTranNo] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSettleInstantLog_wSettleTranNo] DEFAULT (''),
[wUpdBy] [bigint] NOT NULL CONSTRAINT [DF_eSettleInstantLog_wUpdBy] DEFAULT ((0)),
[wDeductExpOpt] [int] NOT NULL,
[wInstantCardCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSettleInstantLog_wInstantCardCodeIn] DEFAULT (''),
[wLocationGrp] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSettleInstantLog_wLocationGrp] DEFAULT (''),
[wGlobalPointFxRate] [numeric] (9, 6) NOT NULL CONSTRAINT [DF_eSettleInstantLog_wGlobalPointFxRate] DEFAULT ((0)),
[wCustomerRid] [bigint] NOT NULL CONSTRAINT [DF_eSettleInstantLog_wCustomerRid] DEFAULT ((0)),
[wRemark] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSettleInstantLog_wRemark] DEFAULT (''),
[wCounter] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSettleInstantLog_wCounter] DEFAULT (''),
[wCurrLst] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSettleInstantLog_wCurrLst] DEFAULT (''),
[wCommLst] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSettleInstantLog_wCommLst] DEFAULT (''),
[wTransferCentreDataSet] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSettleInstantLog_wTransferCentreDataSet] DEFAULT (''),
[wGuid] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSettleInstantLog_wGuid] DEFAULT ('')
) ON [OLTP_DFG] TEXTIMAGE_ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eSettleInstantLog] ADD CONSTRAINT [PK_eSettleInstantLog] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_eSettleInstantLog_01] ON [dbo].[eSettleInstantLog] ([wCurDateTime], [wAgentCodeIn]) ON [OLTP_DFG]
GO

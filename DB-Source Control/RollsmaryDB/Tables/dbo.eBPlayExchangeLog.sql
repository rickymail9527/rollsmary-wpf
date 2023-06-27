CREATE TABLE [dbo].[eBPlayExchangeLog]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wBPlayRefNo] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSeqNo] [int] NOT NULL,
[wTranType] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCashChip] [numeric] (18, 4) NULL,
[wRemark] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAgentCode] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCName] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NULL,
[wGuidGen] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eBPlayExc__wGuid__4CC05EF3] DEFAULT (''),
[wGuidVoid] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eBPlayExc__wStat__4DB4832C] DEFAULT ('A'),
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRequestLog] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
)
GO
ALTER TABLE [dbo].[eBPlayExchangeLog] ADD CONSTRAINT [PK_eBPlayExchangeLog] PRIMARY KEY CLUSTERED ([RowID])
GO
CREATE NONCLUSTERED INDEX [PI_eBPlayExchangeLog02] ON [dbo].[eBPlayExchangeLog] ([wAgentCodeIn], [wGuidGen]) INCLUDE ([wBPlayRefNo])
GO
CREATE NONCLUSTERED INDEX [PI_eBPlayExchangeLog01] ON [dbo].[eBPlayExchangeLog] ([wBPlayRefNo], [wSeqNo], [wStatus])
GO
CREATE NONCLUSTERED INDEX [PI_eBPlayExchangeLog03] ON [dbo].[eBPlayExchangeLog] ([wGuidGen]) INCLUDE ([wBPlayRefNo])
GO

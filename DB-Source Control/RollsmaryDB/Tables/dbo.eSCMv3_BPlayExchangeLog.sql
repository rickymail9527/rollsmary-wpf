CREATE TABLE [dbo].[eSCMv3_BPlayExchangeLog]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wBPlayRefNo] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSeqNo] [int] NOT NULL,
[wTranType] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCashChip] [numeric] (18, 4) NULL,
[wRemark] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAgentCode] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCName] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wGuidGen] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eSCMv3_BPlayExchangeLog__wGuid__4CC05EF3] DEFAULT (''),
[wGuidVoid] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eSCMv3_BPlayExchangeLog__wStat__4DB4832C] DEFAULT ('A'),
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRequestLog] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eSCMv3_BPlayExchangeLog] ADD CONSTRAINT [PK_eSCMv3_BPlayExchangeLog] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_eSCMv3_BPlayExchangeLog02] ON [dbo].[eSCMv3_BPlayExchangeLog] ([wAgentCodeIn], [wGuidGen]) INCLUDE ([wBPlayRefNo]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eSCMv3_BPlayExchangeLog01] ON [dbo].[eSCMv3_BPlayExchangeLog] ([wBPlayRefNo], [wSeqNo], [wStatus]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO

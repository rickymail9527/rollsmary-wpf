CREATE TABLE [dbo].[eRollingCentreExchangeLog]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wSeqNo] [int] NOT NULL,
[wTranType] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCashChip] [decimal] (18, 4) NOT NULL,
[wRemark] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAgentCode] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCName] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wGuidGen] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wGuidVoid] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eRollingCentreExchangeLog] ADD CONSTRAINT [PK_eRollingCentreExchangeLog] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_eRollingCentreExchangeLog01] ON [dbo].[eRollingCentreExchangeLog] ([wGuidGen]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO

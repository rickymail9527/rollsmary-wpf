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
[wCName] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NOT NULL,
[wGuidGen] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wGuidVoid] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
)
GO
ALTER TABLE [dbo].[eRollingCentreExchangeLog] ADD CONSTRAINT [PK_eRollingCentreExchangeLog] PRIMARY KEY CLUSTERED ([RowID])
GO
CREATE NONCLUSTERED INDEX [PI_eRollingCentreExchangeLog01] ON [dbo].[eRollingCentreExchangeLog] ([wGuidGen])
GO

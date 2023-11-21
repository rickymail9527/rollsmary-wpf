CREATE TABLE [dbo].[TelebetCommSet]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[CompNo] [int] NOT NULL,
[YearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CapitalType] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[AgentRatio] [numeric] (18, 4) NOT NULL,
[ShareRatio] [numeric] (18, 4) NOT NULL,
[CommRate] [numeric] (18, 4) NOT NULL,
[ConsumeRate] [numeric] (18, 4) NOT NULL,
[EffectDt] [datetime2] NOT NULL,
[ExpireDt] [datetime2] NULL,
[UpdBy] [bigint] NOT NULL,
[UpdDt] [datetime2] NOT NULL
)
GO
ALTER TABLE [dbo].[TelebetCommSet] ADD CONSTRAINT [PK_TelebetCommSet] PRIMARY KEY CLUSTERED ([RowID])
GO

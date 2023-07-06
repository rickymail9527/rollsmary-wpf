CREATE TABLE [dbo].[ReferrerSettleItemSet]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[RecType] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[YearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Location] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RollTypeCode] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CommRate] [numeric] (18, 4) NOT NULL,
[PointRate] [numeric] (18, 4) NOT NULL,
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_Table_1_SysStatus] DEFAULT ('A'),
[UpdBy] [bigint] NOT NULL,
[UpdDt] [datetime2] NOT NULL CONSTRAINT [DF_ReferrerSettleItemSet_UpdDt] DEFAULT (getdate())
)
GO
ALTER TABLE [dbo].[ReferrerSettleItemSet] ADD CONSTRAINT [PK_ReferrerSettleItemSet] PRIMARY KEY CLUSTERED ([RowID])
GO

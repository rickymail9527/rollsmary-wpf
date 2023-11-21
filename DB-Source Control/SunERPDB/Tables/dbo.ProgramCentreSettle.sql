CREATE TABLE [dbo].[ProgramCentreSettle]
(
[RowID] [bigint] NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL,
[ProgramCentreRID] [bigint] NOT NULL,
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[UUID] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[LocationGrp] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RollingAmt] [numeric] (18, 4) NOT NULL,
[CommAmt] [numeric] (18, 4) NOT NULL,
[CommAmtHKD] [numeric] (18, 4) NOT NULL,
[RewardsAmt] [numeric] (18, 4) NOT NULL,
[RewardsAmtHKD] [numeric] (18, 4) NOT NULL,
[ExpFreeAmt] [numeric] (18, 4) NOT NULL,
[ExpFreeAmtHKD] [numeric] (18, 4) NOT NULL,
[ExpAmt] [numeric] (18, 4) NOT NULL,
[ExpAmtHKD] [numeric] (18, 4) NOT NULL,
[FxRate] [numeric] (12, 6) NOT NULL,
[NetCommAmt] [numeric] (18, 4) NOT NULL,
[NetCommAmtHKD] [numeric] (18, 4) NOT NULL,
[NetRewardsAmt] [numeric] (18, 4) NOT NULL,
[NetRewardsAmtHKD] [numeric] (18, 4) NOT NULL,
[UpdBy] [bigint] NOT NULL,
[UpdDT] [datetime2] NOT NULL,
[ReferrerCommAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_ProgramCentreSettle_ReferrerCommAmt] DEFAULT ((0)),
[ReferrerCommAmtHKD] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_ProgramCentreSettle_ReferrerCommAmtHKD] DEFAULT ((0))
)
GO
ALTER TABLE [dbo].[ProgramCentreSettle] ADD CONSTRAINT [PK_ProgramCentreSettle] PRIMARY KEY CLUSTERED ([RowID])
GO

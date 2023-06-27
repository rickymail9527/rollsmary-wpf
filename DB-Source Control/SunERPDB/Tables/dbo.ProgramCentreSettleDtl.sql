CREATE TABLE [dbo].[ProgramCentreSettleDtl]
(
[RowID] [bigint] NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL,
[ProgramCentreSettleRID] [bigint] NOT NULL,
[ProgramDtlRID] [bigint] NOT NULL,
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[UUID] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CompNo] [int] NOT NULL,
[CageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[LocationGrp] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RollingAmt] [numeric] (18, 4) NOT NULL,
[CommRate] [numeric] (12, 6) NOT NULL,
[RewardsRate] [numeric] (12, 6) NOT NULL,
[CommAmt] [numeric] (18, 4) NOT NULL,
[CommAmtHKD] [numeric] (18, 4) NOT NULL,
[RewardsAmt] [numeric] (18, 4) NOT NULL,
[RewardsAmtHKD] [numeric] (18, 4) NOT NULL,
[FxRate] [numeric] (12, 6) NOT NULL,
[UpdBy] [bigint] NOT NULL,
[UpdDT] [datetime2] NOT NULL,
[ReferrerCommRate] [numeric] (12, 6) NOT NULL CONSTRAINT [DF_ProgramCentreSettleDtl_ReferrerCommRate] DEFAULT ((0)),
[ReferrerCommAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_ProgramCentreSettleDtl_ReferrerCommAmt] DEFAULT ((0)),
[ReferrerCommAmtHKD] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_ProgramCentreSettleDtl_ReferrerCommAmtHKD] DEFAULT ((0))
)
GO
ALTER TABLE [dbo].[ProgramCentreSettleDtl] ADD CONSTRAINT [PK_ProgramCentreSettleDtl] PRIMARY KEY CLUSTERED ([RowID])
GO

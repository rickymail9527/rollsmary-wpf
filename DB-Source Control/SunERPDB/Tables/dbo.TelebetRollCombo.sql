CREATE TABLE [dbo].[TelebetRollCombo]
(
[CompNo] [int] NOT NULL,
[CageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[ChipCode] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[ShowType] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[FxRateChip] [numeric] (12, 6) NOT NULL,
[YearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[UpdBy] [bigint] NULL,
[UpdDT] [datetime2] NULL,
[TelbTranVer] [int] NOT NULL CONSTRAINT [DF_TelebetRollCombo_TelebetVersion] DEFAULT ((1))
)
GO
ALTER TABLE [dbo].[TelebetRollCombo] ADD CONSTRAINT [PK_TelebetRollCombo] PRIMARY KEY CLUSTERED ([CompNo], [CageCodeIn], [ChipCode], [CurrCode], [ShowType], [YearMth], [TelbTranVer])
GO

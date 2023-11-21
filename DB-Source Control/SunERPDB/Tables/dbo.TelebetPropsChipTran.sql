CREATE TABLE [dbo].[TelebetPropsChipTran]
(
[RowID] [bigint] NOT NULL,
[CompNo] [int] NOT NULL,
[CageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL,
[YearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[ECityPlayType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_Table_1_wEPlayType] DEFAULT (''),
[CurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[ChipCode] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CashChipAmt] [numeric] (18, 4) NOT NULL,
[NNChipAmt] [numeric] (18, 4) NOT NULL,
[SysStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[ResponseStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RefRID] [bigint] NOT NULL,
[UpdBy] [bigint] NOT NULL,
[UpdDT] [datetime2] NOT NULL,
[UUID_ChipB] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_TelebetPropsChipTran_UUID_ChipB] DEFAULT (''),
[UUID_Rolling] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_TelebetPropsChipTran_UUID_Rolling] DEFAULT (''),
[ReservedBy] [bigint] NOT NULL CONSTRAINT [DF_TelebetPropsChipTran_ReservedBy] DEFAULT ((0))
)
GO
ALTER TABLE [dbo].[TelebetPropsChipTran] ADD CONSTRAINT [PK_TelebetPropsChipTran] PRIMARY KEY CLUSTERED ([RowID])
GO

CREATE TABLE [dbo].[SpecificCommissionApplicationDtl]
(
[RowID] [bigint] NOT NULL,
[RefRID] [bigint] NOT NULL,
[MainType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[SubType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_SpecificCommissionApplicationDtl_SubType] DEFAULT (''),
[AppliedAmt] [numeric] (18, 4) NULL,
[CurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[ExtraPoint] [numeric] (18, 4) NULL,
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL,
[CreatedBy] [bigint] NOT NULL,
[UpdDt] [datetime2] NOT NULL,
[UpdBy] [bigint] NOT NULL
)
GO
ALTER TABLE [dbo].[SpecificCommissionApplicationDtl] ADD CONSTRAINT [PK__Specific__FFEE74514D2C3AD9] PRIMARY KEY CLUSTERED ([RowID])
GO

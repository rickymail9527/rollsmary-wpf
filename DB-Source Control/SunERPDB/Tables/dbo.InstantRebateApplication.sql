CREATE TABLE [dbo].[InstantRebateApplication]
(
[RowID] [bigint] NOT NULL,
[CompNo] [int] NULL CONSTRAINT [DF_InstantRebateApplication_CompNo] DEFAULT ((0)),
[CurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF_InstantRebateApplication_CurrCode] DEFAULT (''),
[AppliedAmt] [numeric] (18, 4) NULL CONSTRAINT [DF_InstantRebateApplication_AppliedAmt] DEFAULT ((0)),
[CustomerRID] [bigint] NOT NULL,
[TokenStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_InstantRebateApplication_TokenStatus] DEFAULT ('N'),
[TokenUpdBy] [bigint] NULL,
[TokenUpdDt] [datetime2] NULL,
[ReferRID] [bigint] NOT NULL CONSTRAINT [DF_InstantRebateApplication_ReferRID] DEFAULT ((0)),
[CustType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_InstantRebateApplication_CustType] DEFAULT ('')
)
GO
ALTER TABLE [dbo].[InstantRebateApplication] ADD CONSTRAINT [PK_InstantRebateApplication] PRIMARY KEY CLUSTERED ([RowID])
GO

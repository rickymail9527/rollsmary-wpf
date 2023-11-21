CREATE TABLE [dbo].[PenaltyApplicationDtl]
(
[RowID] [bigint] NOT NULL,
[RefRID] [bigint] NOT NULL,
[CreditControlExtRID] [bigint] NULL,
[MainType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[AppliedAmt] [numeric] (18, 4) NOT NULL,
[CurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL,
[CreatedBy] [bigint] NOT NULL,
[UpdDt] [datetime2] NOT NULL,
[UpdBy] [bigint] NOT NULL
)
GO
ALTER TABLE [dbo].[PenaltyApplicationDtl] ADD CONSTRAINT [PK__PenaltyA__FFEE745189181D23] PRIMARY KEY CLUSTERED  ([RowID])
GO

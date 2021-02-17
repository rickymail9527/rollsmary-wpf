CREATE TABLE [dbo].[ReturnedCommissionApplicationDtl]
(
[RowID] [bigint] NOT NULL,
[RefRID] [bigint] NOT NULL,
[AppliedAmt] [numeric] (18, 4) NULL,
[CurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL,
[CreatedBy] [bigint] NOT NULL,
[UpdDt] [datetime2] NOT NULL,
[UpdBy] [bigint] NOT NULL
)
GO
ALTER TABLE [dbo].[ReturnedCommissionApplicationDtl] ADD CONSTRAINT [PK__Returned__FFEE745185ED0B6E] PRIMARY KEY CLUSTERED  ([RowID])
GO

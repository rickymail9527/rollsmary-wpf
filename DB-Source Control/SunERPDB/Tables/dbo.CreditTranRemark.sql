CREATE TABLE [dbo].[CreditTranRemark]
(
[RowID] [bigint] NOT NULL,
[CreditTranRID] [bigint] NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_CreditTranRemark_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[AmountHKD] [numeric] (18, 4) NOT NULL,
[OutstandingHKD] [numeric] (18, 4) NOT NULL,
[PenaltyHKD] [numeric] (18, 4) NOT NULL,
[DayPassed] [int] NOT NULL,
[Remark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[IsSMS] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditTranRemark_RecStatus] DEFAULT ('A'),
[UpdBy] [bigint] NOT NULL,
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_CreditTranRemark_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
)
GO
ALTER TABLE [dbo].[CreditTranRemark] ADD CONSTRAINT [PK_CreditTranRemark] PRIMARY KEY CLUSTERED  ([RowID])
GO

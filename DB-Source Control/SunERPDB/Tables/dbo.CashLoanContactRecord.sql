CREATE TABLE [dbo].[CashLoanContactRecord]
(
[RowID] [bigint] NOT NULL,
[ContactRID] [bigint] NOT NULL,
[Extension] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[ExtensionName] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Src] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Dst] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[StartTime] [datetime2] NOT NULL,
[Answer] [datetime2] NOT NULL,
[EndTime] [datetime2] NOT NULL,
[Duration] [int] NOT NULL,
[Billsec] [int] NOT NULL,
[Disposition] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RecordFile] [varchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Direct] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CashLoanContactRecord_RecStatus] DEFAULT ('A'),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_CashLoanContactRecord_UpdBy] DEFAULT ((1000000000)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_CashLoanContactRecord_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
)
GO
ALTER TABLE [dbo].[CashLoanContactRecord] ADD CONSTRAINT [PK_CashLoanContactRecord] PRIMARY KEY CLUSTERED  ([RowID])
GO

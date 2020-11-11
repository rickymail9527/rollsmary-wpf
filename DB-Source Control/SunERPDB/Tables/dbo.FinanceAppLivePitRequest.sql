CREATE TABLE [dbo].[FinanceAppLivePitRequest]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[QRCodeID] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[CompNo] [int] NULL,
[CageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[CustReferRID] [bigint] NULL,
[CustName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[CustTel] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[TranType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[ResponseRemark] [nvarchar] (2000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[AppointmentCode] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Title] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[CurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Amt] [numeric] (18, 4) NULL,
[UpdBy] [bigint] NULL,
[UpdDT] [datetime2] NULL,
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[UUID] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[LoginAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
)
GO
ALTER TABLE [dbo].[FinanceAppLivePitRequest] ADD PRIMARY KEY CLUSTERED  ([RowID])
GO

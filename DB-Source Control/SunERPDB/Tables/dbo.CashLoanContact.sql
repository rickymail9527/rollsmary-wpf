CREATE TABLE [dbo].[CashLoanContact]
(
[RowID] [bigint] NOT NULL,
[RefNo] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_CashLoanContact_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[ContactType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[ContactDate] [date] NOT NULL,
[Remark] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[NextFollowDate] [date] NOT NULL,
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CashLoanContact_RecStatus] DEFAULT ('A'),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_CashLoanContact_UpdBy] DEFAULT ((1000000000)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_CashLoanContact_UpdDT] DEFAULT ([dbo].[fnUTC8Now]()),
[AppointmentStatus] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CashLoanContact_AppointmentStatus] DEFAULT (''),
[AppointmentContactDate] [date] NULL,
[AppointmentDate] [date] NULL,
[AppointmentCount] [int] NOT NULL CONSTRAINT [DF_CashLoanContact_AppointmentCount] DEFAULT ((0)),
[ResponseStatus] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CannotContactDate] [date] NULL,
[SolutionRID] [bigint] NOT NULL,
[HaveSolution] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CashLoanContact_HaveSolution] DEFAULT ('N'),
[IsNotice] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CashLoanContact_IsNotice] DEFAULT ('N'),
[PresidentAppointment] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CashLoanContact_PresidentAppointment] DEFAULT ('N')
)
GO
ALTER TABLE [dbo].[CashLoanContact] ADD CONSTRAINT [PK_CashLoanContact] PRIMARY KEY CLUSTERED  ([RowID])
GO

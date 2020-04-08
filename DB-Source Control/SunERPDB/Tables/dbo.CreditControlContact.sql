CREATE TABLE [dbo].[CreditControlContact]
(
[RowID] [bigint] NOT NULL,
[CompNo] [int] NOT NULL,
[CageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF__CreditCon__CrtTi__5B651AB3] DEFAULT ([dbo].[fnUTC8Now]()),
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[ContactType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[ContactDate] [date] NOT NULL,
[Response] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Solution] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Remark] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[NextFollowDate] [date] NOT NULL,
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[UpdBy] [bigint] NOT NULL,
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF__CreditCon__UpdDT__5C593EEC] DEFAULT ([dbo].[fnUTC8Now]()),
[AppointmentStatus] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[AppointmentContactDate] [date] NULL,
[AppointmentDate] [date] NULL,
[AppointmentCount] [int] NOT NULL,
[SolutionExpDate] [date] NULL,
[SolutionStatus] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[ResponseStatus] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CannotContactDate] [date] NULL,
[IsNotice] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[IOUOutstanding] [numeric] (18, 4) NOT NULL,
[IOUOverdue] [numeric] (18, 4) NOT NULL,
[Penalty] [numeric] (18, 4) NOT NULL,
[IOUOutstandingF] [numeric] (18, 4) NOT NULL,
[IOUOutstandingY] [numeric] (18, 4) NOT NULL,
[DayPassed] [int] NOT NULL CONSTRAINT [DF_CreditControlContact_DayPassed] DEFAULT ((0)),
[SolutionRID] [bigint] NOT NULL CONSTRAINT [DF_CreditControlContact_SolutionRID] DEFAULT ((0)),
[HaveSolution] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditControlContact_HaveSolution] DEFAULT (' '),
[PresidentAppointment] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditControlContact_PresidentAppointment] DEFAULT ('N')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[CreditControlContact] ADD CONSTRAINT [PK__CreditCo__FFEE7451421BF07A] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'開始通知約見日', 'SCHEMA', N'dbo', 'TABLE', N'CreditControlContact', 'COLUMN', N'AppointmentContactDate'
GO
EXEC sp_addextendedproperty N'MS_Description', N'約見次數', 'SCHEMA', N'dbo', 'TABLE', N'CreditControlContact', 'COLUMN', N'AppointmentCount'
GO
EXEC sp_addextendedproperty N'MS_Description', N'約見日期', 'SCHEMA', N'dbo', 'TABLE', N'CreditControlContact', 'COLUMN', N'AppointmentDate'
GO
EXEC sp_addextendedproperty N'MS_Description', N'約見狀態', 'SCHEMA', N'dbo', 'TABLE', N'CreditControlContact', 'COLUMN', N'AppointmentStatus'
GO
EXEC sp_addextendedproperty N'MS_Description', N'開始聯絡不上', 'SCHEMA', N'dbo', 'TABLE', N'CreditControlContact', 'COLUMN', N'CannotContactDate'
GO
EXEC sp_addextendedproperty N'MS_Description', N'聯絡日期', 'SCHEMA', N'dbo', 'TABLE', N'CreditControlContact', 'COLUMN', N'ContactDate'
GO
EXEC sp_addextendedproperty N'MS_Description', N'聯絡方式', 'SCHEMA', N'dbo', 'TABLE', N'CreditControlContact', 'COLUMN', N'ContactType'
GO
EXEC sp_addextendedproperty N'MS_Description', N'提示', 'SCHEMA', N'dbo', 'TABLE', N'CreditControlContact', 'COLUMN', N'IsNotice'
GO
EXEC sp_addextendedproperty N'MS_Description', N'下次需跟進日期', 'SCHEMA', N'dbo', 'TABLE', N'CreditControlContact', 'COLUMN', N'NextFollowDate'
GO
EXEC sp_addextendedproperty N'MS_Description', N'備註', 'SCHEMA', N'dbo', 'TABLE', N'CreditControlContact', 'COLUMN', N'Remark'
GO
EXEC sp_addextendedproperty N'MS_Description', N'回應', 'SCHEMA', N'dbo', 'TABLE', N'CreditControlContact', 'COLUMN', N'Response'
GO
EXEC sp_addextendedproperty N'MS_Description', N'接聽狀態', 'SCHEMA', N'dbo', 'TABLE', N'CreditControlContact', 'COLUMN', N'ResponseStatus'
GO
EXEC sp_addextendedproperty N'MS_Description', N'方案', 'SCHEMA', N'dbo', 'TABLE', N'CreditControlContact', 'COLUMN', N'Solution'
GO
EXEC sp_addextendedproperty N'MS_Description', N'方案到期日', 'SCHEMA', N'dbo', 'TABLE', N'CreditControlContact', 'COLUMN', N'SolutionExpDate'
GO
EXEC sp_addextendedproperty N'MS_Description', N'方案達標情況', 'SCHEMA', N'dbo', 'TABLE', N'CreditControlContact', 'COLUMN', N'SolutionStatus'
GO

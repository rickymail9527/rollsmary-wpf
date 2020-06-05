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
)
GO
ALTER TABLE [dbo].[CreditControlContact] ADD CONSTRAINT [PK__CreditCo__FFEE7451421BF07A] PRIMARY KEY CLUSTERED  ([RowID])
GO
CREATE NONCLUSTERED INDEX [CreditControlContact_idx01] ON [dbo].[CreditControlContact] ([AgentCodeIn]) INCLUDE ([CrtTimestamp], [RecStatus], [SolutionRID])
GO

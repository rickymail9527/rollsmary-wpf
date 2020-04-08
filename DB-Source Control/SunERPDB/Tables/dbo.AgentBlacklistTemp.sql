CREATE TABLE [dbo].[AgentBlacklistTemp]
(
[AgentCName] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[AgentTansliterate] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[BirthDate] [datetime] NULL,
[IDTypeName] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[IDNo] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[ProhibitDatePeriodStr] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Remark] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[ProhibitStartDate] [date] NULL,
[ProhibitEndDate] [date] NULL
) ON [PRIMARY]
GO

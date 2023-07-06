CREATE TABLE [dbo].[FinAppIVRInfo]
(
[DialCode] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Tel] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NULL,
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[AppsId] [varchar] (80) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[ActionType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RefGuid] [nvarchar] (256) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL
)
GO

CREATE TYPE [dbo].[TeamMember] AS TABLE
(
[Team] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Member] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[YearMonth] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAgentCodeIn] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
)
GO

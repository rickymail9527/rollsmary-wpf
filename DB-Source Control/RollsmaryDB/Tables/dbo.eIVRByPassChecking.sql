CREATE TABLE [dbo].[eIVRByPassChecking]
(
[wCurDateTime] [datetime2] NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCheckAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wPageAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wIVRPwd] [varchar] (64) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wGuid] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wStatus] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [OLTP_DFG]
GO

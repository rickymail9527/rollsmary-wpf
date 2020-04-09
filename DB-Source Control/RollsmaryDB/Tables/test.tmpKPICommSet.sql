CREATE TABLE [test].[tmpKPICommSet]
(
[tmpRowID] [bigint] NOT NULL,
[wGroupID] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCommType] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wLocation] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wType] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wWinLossType] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCurrCode] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCommRate] [decimal] (18, 6) NULL,
[wTeamLocation] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wYear] [varchar] (4) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wMonth] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [OLTP_DFG]
GO

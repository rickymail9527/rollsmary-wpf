CREATE TABLE [dbo].[mAgentInOutPeriod]
(
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wYear] [varchar] (4) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wMonth] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wInDateCount] [int] NOT NULL,
[wOutDateCount] [int] NOT NULL,
[wInCount] [int] NOT NULL,
[wOutCount] [int] NOT NULL,
[wCutOffDate] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wType] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentInOutPeriod_wType] DEFAULT ('A')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mAgentInOutPeriod] ADD CONSTRAINT [PK_mAgentInOutPeriod] PRIMARY KEY CLUSTERED  ([wAgentCodeIn], [wYear], [wMonth]) ON [OLTP_DFG]
GO

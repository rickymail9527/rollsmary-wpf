CREATE TABLE [dbo].[mAgentLabelIdentityHist]
(
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wDepartmentCD] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wYearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wValue] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mAgentLabelIdentityHist] ADD CONSTRAINT [PK_mAgentLabelIdentityHist] PRIMARY KEY CLUSTERED  ([wAgentCodeIn], [wDepartmentCD], [wYearMth], [wType]) ON [OLTP_DFG]
GO

CREATE TABLE [dbo].[mAgentContactMethod]
(
[RowID] [bigint] NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wPriority] [int] NOT NULL CONSTRAINT [DF__mAgentCon__wPrio__6B68DA57] DEFAULT ((5)),
[wType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wValue] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRemark] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgentCon__wRema__6C5CFE90] DEFAULT (N''),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgentCon__wStat__6D5122C9] DEFAULT ('A'),
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mAgentContactMethod] ADD CONSTRAINT [PK_mAgentContact] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_mAgentContactMethod01] ON [dbo].[mAgentContactMethod] ([wAgentCodeIn], [wStatus]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO

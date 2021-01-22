CREATE TABLE [dbo].[mAgentCategory]
(
[RowID] [bigint] NOT NULL,
[wType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgentCat__wType__4E61BBFE] DEFAULT (''),
[wValue] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgentCat__wValu__4F55E037] DEFAULT (''),
[wYearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgentCat__wYear__504A0470] DEFAULT (''),
[wUpdBy] [bigint] NOT NULL CONSTRAINT [DF_mAgentCategory_wUpdBy] DEFAULT ((0)),
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF_mAgentCategory_wUpdDt] DEFAULT ([dbo].[fnUTC8Now]()),
[wRemark] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentCategory_wRemark] DEFAULT ('')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mAgentCategory] ADD CONSTRAINT [PI_mAgentCategory01] PRIMARY KEY NONCLUSTERED  ([RowID]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE CLUSTERED INDEX [PK_mAgentCategory] ON [dbo].[mAgentCategory] ([wType], [wValue], [wYearMth]) ON [OLTP_DFG]
GO

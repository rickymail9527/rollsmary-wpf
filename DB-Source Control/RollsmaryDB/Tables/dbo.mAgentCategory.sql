CREATE TABLE [dbo].[mAgentCategory]
(
[RowID] [bigint] NOT NULL,
[wType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentCategory_wType] DEFAULT (''),
[wValue] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentCategory_wValue] DEFAULT (''),
[wYearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentCategory_wYearMth] DEFAULT (''),
[wUpdBy] [bigint] NOT NULL CONSTRAINT [DF_mAgentCategory_wUpdBy] DEFAULT ((0)),
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF_mAgentCategory_wUpdDt] DEFAULT ([dbo].[fnUTC8Now]()),
[wRemark] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentCategory_wRemark] DEFAULT ('')
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[mAgentCategory] ADD CONSTRAINT [PI_mAgentCategory01] PRIMARY KEY NONCLUSTERED  ([RowID]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE CLUSTERED INDEX [PK_mAgentCategory] ON [dbo].[mAgentCategory] ([wType], [wValue], [wYearMth]) ON [PRIMARY]
GO
EXEC sp_addextendedproperty N'MS_Description', N'備註', 'SCHEMA', N'dbo', 'TABLE', N'mAgentCategory', 'COLUMN', N'wRemark'
GO
EXEC sp_addextendedproperty N'MS_Description', N'用作記錄每月每種戶口類別', 'SCHEMA', N'dbo', 'TABLE', N'mAgentCategory', 'COLUMN', N'wType'
GO

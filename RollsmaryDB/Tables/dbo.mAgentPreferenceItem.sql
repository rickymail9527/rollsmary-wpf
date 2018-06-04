CREATE TABLE [dbo].[mAgentPreferenceItem]
(
[RowID] [bigint] NOT NULL,
[wParentCd] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCode] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wValue] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSeqNo] [int] NOT NULL CONSTRAINT [DF_mAgentPreferenceItem_wSeqNo] DEFAULT ((0)),
[wIsNegative] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentPreferenceItem_wIsNegative] DEFAULT ('N'),
[wIsSystem] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentPreferenceItem_wIsSystem] DEFAULT ('Y'),
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mAgentPreferenceItem] ADD CONSTRAINT [PK_mAgentPreferenceItem] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_mAgentPreferenceItem_01] ON [dbo].[mAgentPreferenceItem] ([wParentCd], [wCode]) ON [OLTP_IFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'是否負面分類', 'SCHEMA', N'dbo', 'TABLE', N'mAgentPreferenceItem', 'COLUMN', N'wIsNegative'
GO

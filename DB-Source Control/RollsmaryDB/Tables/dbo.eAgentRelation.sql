CREATE TABLE [dbo].[eAgentRelation]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wCurDateTime] [datetime2] NOT NULL,
[wCompNo] [int] NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRelateAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRelation] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__eAgentRel__wUpdD__4F5F3681] DEFAULT ([dbo].[fnUTC8Now]()),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eAgentRel__wStat__50535ABA] DEFAULT ('A')
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[eAgentRelation] ADD CONSTRAINT [PK__eAgentRe__FFEE74513A52F41E] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
EXEC sp_addextendedproperty N'MS_Description', N'Ref in mLookup', 'SCHEMA', N'dbo', 'TABLE', N'eAgentRelation', 'COLUMN', N'wRelation'
GO
EXEC sp_addextendedproperty N'MS_Description', N'A | T', 'SCHEMA', N'dbo', 'TABLE', N'eAgentRelation', 'COLUMN', N'wStatus'
GO

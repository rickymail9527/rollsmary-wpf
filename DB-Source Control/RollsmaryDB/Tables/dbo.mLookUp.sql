CREATE TABLE [dbo].[mLookUp]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wType] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCode] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mLookUp__wCode__33D7179D] DEFAULT (''),
[wSeqNo] [smallint] NULL CONSTRAINT [DF__mLookUp__wSeqNo__540E11AE] DEFAULT ((0)),
[wTitle] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wDescr] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wActive] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mLookUp__wActive__550235E7] DEFAULT ('Y'),
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__mLookUp__wUpdDt__27EECCF7] DEFAULT ([dbo].[fnUTC8Now]()),
[wUserLineGrp] [nvarchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mLookUp__wUserLi__32E2F364] DEFAULT ('GLOBAL'),
[wParentCode] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCanEdit] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mLookUp__wCanEdi__0C6844C1] DEFAULT ('N'),
[wCanSelect] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mLookUp__wCanSel__0E508D33] DEFAULT ('Y')
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[mLookUp] ADD CONSTRAINT [PK_mLookUp] PRIMARY KEY CLUSTERED  ([wType], [wCode], [wActive], [wUserLineGrp]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [PI_mLookUp01] ON [dbo].[mLookUp] ([wType], [wActive]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'N = Sys
Y = Usr', 'SCHEMA', N'dbo', 'TABLE', N'mLookUp', 'COLUMN', N'wCanEdit'
GO
EXEC sp_addextendedproperty N'MS_Description', N'N = User can''t select, Sys fill.
Y = Normal.', 'SCHEMA', N'dbo', 'TABLE', N'mLookUp', 'COLUMN', N'wCanSelect'
GO

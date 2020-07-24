CREATE TABLE [dbo].[mLevelSet]
(
[RowID] [int] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[wAgentLevel] [int] NULL,
[wCName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wEName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRollUse] [smallint] NULL,
[wMarkerUse] [smallint] NULL,
[wStoreUse] [smallint] NULL,
[wExpenseUse] [smallint] NULL,
[wSettleItemSetUse] [smallint] NULL,
[wHidden] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mLevelSet__wHidd__0269D93B] DEFAULT ('N')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mLevelSet] ADD CONSTRAINT [PK_mLevelSet] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

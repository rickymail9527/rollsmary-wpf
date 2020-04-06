CREATE TABLE [dbo].[mEventRule]
(
[RowID] [bigint] NOT NULL,
[wName] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wDesc] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCheckQuery] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCalQuery] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mEventRul__wStat__3640E501] DEFAULT ('A'),
[wGiftType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
ALTER TABLE [dbo].[mEventRule] ADD CONSTRAINT [PK__mEventRu__FFEE7451B9576B00] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
EXEC sp_addextendedproperty N'MS_Description', N'POINTS | ITEM | CASH', 'SCHEMA', N'dbo', 'TABLE', N'mEventRule', 'COLUMN', N'wGiftType'
GO
EXEC sp_addextendedproperty N'MS_Description', N'A | T', 'SCHEMA', N'dbo', 'TABLE', N'mEventRule', 'COLUMN', N'wStatus'
GO

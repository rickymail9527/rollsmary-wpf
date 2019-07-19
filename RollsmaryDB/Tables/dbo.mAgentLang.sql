CREATE TABLE [dbo].[mAgentLang]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL CONSTRAINT [DF__mAgentLan__wComp__17036CC0] DEFAULT ((0)),
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgentLan__wCage__17F790F9] DEFAULT (''),
[wLangCode] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgentLan__wLang__18EBB532] DEFAULT (''),
[wCName] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgentLan__wCNam__19DFD96B] DEFAULT (''),
[wEName] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgentLan__wENam__1AD3FDA4] DEFAULT (''),
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__mAgentLan__wUpdD__1328BA3B] DEFAULT ([dbo].[fnUTC8Now]())
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[mAgentLang] ADD CONSTRAINT [PK__mAgentLang__160F4887] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO

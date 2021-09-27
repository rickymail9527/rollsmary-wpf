CREATE TABLE [dbo].[mAgentLang]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL CONSTRAINT [DF__mAgentLan__wComp__2296B1AB] DEFAULT ((0)),
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgentLan__wCage__238AD5E4] DEFAULT (''),
[wLangCode] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgentLan__wLang__247EFA1D] DEFAULT (''),
[wCName] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgentLan__wCNam__25731E56] DEFAULT (''),
[wEName] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgentLan__wENam__2667428F] DEFAULT (''),
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__mAgentLan__wUpdD__275B66C8] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mAgentLang] ADD CONSTRAINT [PK__mAgentLang__160F4887] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

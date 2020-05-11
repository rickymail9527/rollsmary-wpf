CREATE TABLE [dbo].[QuestionnaireLang]
(
[ItemCode] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[LangCode] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Version] [int] NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_QuestionnaireLang_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[Title] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[QuestionnaireLang] ADD CONSTRAINT [PK_QuestionnaireLang] PRIMARY KEY CLUSTERED  ([ItemCode], [LangCode], [Version]) ON [OLTP_DFG]
GO

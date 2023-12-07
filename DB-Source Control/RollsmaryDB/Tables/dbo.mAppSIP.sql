CREATE TABLE [dbo].[mAppSIP]
(
[RowID] [bigint] NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wDialCode] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wTel] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NULL,
[wAppCode] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSIPNumber] [varchar] (25) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wUpdDt] [datetime2] NOT NULL
)
GO
ALTER TABLE [dbo].[mAppSIP] ADD CONSTRAINT [PK_mAppSIP] PRIMARY KEY CLUSTERED ([RowID])
GO

CREATE TABLE [dbo].[mAppsVerCheck]
(
[wSeqID] [int] NOT NULL IDENTITY(1, 1),
[wVersion] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wUpdateNeeded] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAppsID] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mAppsVerCheck] ADD CONSTRAINT [mAppsVerCheck_pk] PRIMARY KEY CLUSTERED  ([wSeqID]) ON [OLTP_DFG]
GO

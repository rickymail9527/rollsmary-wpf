CREATE TABLE [dbo].[mAppsUserCheck]
(
[RowID] [int] NOT NULL IDENTITY(1, 1),
[wUuid] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wActive] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAppsUser__wActi__004C869F] DEFAULT ('Y')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mAppsUserCheck] ADD CONSTRAINT [PK_mAppsUserCheck] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

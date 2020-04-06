CREATE TABLE [dbo].[mAppsUserCheck]
(
[RowID] [int] NOT NULL IDENTITY(1, 1),
[wUuid] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wActive] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAppsUserCheck_wActive] DEFAULT ('Y')
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[mAppsUserCheck] ADD CONSTRAINT [PK_mAppsUserCheck] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO

CREATE TABLE [dbo].[BlackListTemp]
(
[名單] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[譯音] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[出生日期] [datetime] NULL,
[證件類別] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[編號] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[禁止期限] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[備註] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[F11] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[F12] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[F16] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[F17] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRowId] [int] NOT NULL IDENTITY(1, 1)
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[BlackListTemp] ADD CONSTRAINT [PK__BlackLis__D2DA8EC983E68845] PRIMARY KEY CLUSTERED  ([wRowId]) ON [OLTP_DFG]
GO

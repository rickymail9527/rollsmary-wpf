CREATE TABLE [dbo].[AgentBlacklistTemp3]
(
[黑名單來源] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[場館] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[名單(名稱)] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[譯音] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[出生日期] [datetime] NULL,
[證件類別] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[編號] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[禁止期限] [datetime] NULL,
[備註] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[F10] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[F11] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[F12] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[F13] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[F14] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[F15] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[F16] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[F17] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[F18] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[F19] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[RowNum] [int] NOT NULL IDENTITY(1, 1)
) ON [OLTP_DFG]
GO

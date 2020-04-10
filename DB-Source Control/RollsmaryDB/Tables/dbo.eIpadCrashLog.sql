CREATE TABLE [dbo].[eIpadCrashLog]
(
[ID] [bigint] NOT NULL IDENTITY(1, 1),
[exception] [nvarchar] (4000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[crashTime] [datetime] NOT NULL,
[userName] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[version] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eIpadCrashLog] ADD CONSTRAINT [PK_eIpadCrashLog] PRIMARY KEY CLUSTERED  ([ID]) ON [OLTP_DFG]
GO

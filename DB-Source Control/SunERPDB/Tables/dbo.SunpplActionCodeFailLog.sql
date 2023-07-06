CREATE TABLE [dbo].[SunpplActionCodeFailLog]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[CrtTimestamp] [datetime2] NOT NULL,
[UsrRID] [bigint] NOT NULL,
[LockType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_SunpplActionCodeFailLog_UpdBy] DEFAULT ('0')
)
GO
ALTER TABLE [dbo].[SunpplActionCodeFailLog] ADD CONSTRAINT [PK_SunpplActionCodeFailLog] PRIMARY KEY CLUSTERED ([RowID])
GO
CREATE NONCLUSTERED INDEX [idx_SunpplActionCodeFailLog_01] ON [dbo].[SunpplActionCodeFailLog] ([UsrRID], [CrtTimestamp] DESC)
GO

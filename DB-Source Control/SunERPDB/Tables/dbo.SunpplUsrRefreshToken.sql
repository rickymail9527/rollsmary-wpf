CREATE TABLE [dbo].[SunpplUsrRefreshToken]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[CrtTimestamp] [datetime2] NOT NULL,
[UsrRID] [bigint] NOT NULL,
[Token] [nvarchar] (256) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[IsRuntime] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_SunPeopleUsrRefreshToken_RecStatus] DEFAULT ('N'),
[UpdDT] [datetime2] NOT NULL,
[TokenType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_SunpplUsrRefreshToken_TokenType] DEFAULT ('ACCESS')
)
GO
ALTER TABLE [dbo].[SunpplUsrRefreshToken] ADD CONSTRAINT [PK_SunPeopleUsrRefreshToken] PRIMARY KEY CLUSTERED ([RowID])
GO
CREATE NONCLUSTERED INDEX [SunpplUsrRefreshToken_idx01] ON [dbo].[SunpplUsrRefreshToken] ([UsrRID]) INCLUDE ([IsRuntime])
GO
CREATE NONCLUSTERED INDEX [SunpplUsrRefreshToken_idx02] ON [dbo].[SunpplUsrRefreshToken] ([UsrRID], [TokenType]) INCLUDE ([CrtTimestamp])
GO

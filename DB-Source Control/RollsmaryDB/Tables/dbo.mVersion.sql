CREATE TABLE [dbo].[mVersion]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wVersion] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wForceUpdate] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mVersion_wForceUpdate] DEFAULT ('N'),
[wType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__mVersion__wUpdDt__06BB23BA] DEFAULT ([dbo].[fnUTC8Now]())
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[mVersion] ADD CONSTRAINT [PK_mVersion] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO

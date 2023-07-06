CREATE TABLE [dbo].[eSMSMessage]
(
[RowID] [bigint] NOT NULL,
[wRefRowID] [bigint] NOT NULL,
[wLang] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL DEFAULT (''),
[wMessage] [nvarchar] (4000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wArchive] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL DEFAULT ('N')
)
GO
ALTER TABLE [dbo].[eSMSMessage] ADD CONSTRAINT [PK_eSMSMessage_1] PRIMARY KEY NONCLUSTERED ([RowID])
GO
CREATE CLUSTERED INDEX [IdxC_eSMSMessage_01_wRefRowID] ON [dbo].[eSMSMessage] ([wRefRowID], [wLang])
GO

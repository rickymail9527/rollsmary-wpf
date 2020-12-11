CREATE TABLE [dbo].[GiftLanguage]
(
[RowID] [bigint] NOT NULL,
[Name] [nvarchar] (50) NOT NULL,
[Code] [varchar] (10) NOT NULL,
[EnglishShortName] [varchar] (10) NOT NULL,
[EnglishTitle] [varchar] (50) NOT NULL,
[IsDefault] [bit] NOT NULL,
[RecStatus] [char] (1) NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL,
[UpdDT] [datetime2] NOT NULL,
[UpdBy] [bigint] NOT NULL,
[CrtBy] [bigint] NOT NULL
)
GO
ALTER TABLE [dbo].[GiftLanguage] ADD CONSTRAINT [PK_GiftLanguage] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE UNIQUE NONCLUSTERED INDEX [GiftLanguage_1] ON [dbo].[GiftLanguage] ([Code]) ON [OLTP_IFG]
GO

CREATE TABLE [dbo].[GiftDisplayItemTranslation]
(
[RowID] [bigint] NOT NULL,
[GiftDisplayItemRID] [bigint] NOT NULL,
[LanguageCode] [varchar] (10) NOT NULL,
[Content] [nvarchar] (500) NOT NULL,
[RecStatus] [char] (1) NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL,
[UpdDT] [datetime2] NOT NULL,
[UpdBy] [bigint] NOT NULL,
[CrtBy] [bigint] NOT NULL
)
GO
ALTER TABLE [dbo].[GiftDisplayItemTranslation] ADD CONSTRAINT [PK_CollectionCategoryTranslation] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE UNIQUE NONCLUSTERED INDEX [UI_GiftDisplayItemTranslation_1] ON [dbo].[GiftDisplayItemTranslation] ([GiftDisplayItemRID], [LanguageCode], [RecStatus]) WHERE ([RecStatus]='A') ON [OLTP_IFG]
GO

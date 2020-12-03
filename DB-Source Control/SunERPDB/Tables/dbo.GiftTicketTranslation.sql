CREATE TABLE [dbo].[GiftTicketTranslation]
(
[RowID] [bigint] NOT NULL,
[GiftTicketRID] [bigint] NOT NULL,
[LanguageCode] [varchar] (10) NOT NULL,
[Name] [nvarchar] (200) NOT NULL,
[Content] [nvarchar] (max) NOT NULL,
[TermAndCondition] [nvarchar] (max) NOT NULL,
[RecStatus] [char] (1) NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL,
[CrtBy] [bigint] NOT NULL,
[UpdDT] [datetime2] NOT NULL,
[UpdBy] [bigint] NOT NULL
)
GO
ALTER TABLE [dbo].[GiftTicketTranslation] ADD PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE UNIQUE NONCLUSTERED INDEX [UI_GiftTicketTranslation_1] ON [dbo].[GiftTicketTranslation] ([GiftTicketRID], [LanguageCode], [RecStatus]) WHERE ([RecStatus]='A') ON [OLTP_IFG]
GO

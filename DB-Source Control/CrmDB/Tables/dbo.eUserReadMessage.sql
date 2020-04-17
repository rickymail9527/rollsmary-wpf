CREATE TABLE [dbo].[eUserReadMessage]
(
[RowID] [bigint] NOT NULL,
[wUserRid] [bigint] NULL,
[wRequestRid] [bigint] NULL,
[wLastMessageId] [bigint] NULL
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[eUserReadMessage] ADD CONSTRAINT [PK__eUserRea__FFEE74510C00042D] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO

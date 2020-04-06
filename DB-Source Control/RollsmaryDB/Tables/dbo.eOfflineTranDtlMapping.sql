CREATE TABLE [dbo].[eOfflineTranDtlMapping]
(
[RowID] [bigint] NOT NULL,
[wHeadTranDtlRID] [bigint] NOT NULL CONSTRAINT [DF_eOfflineTranDtlMapping_wHeadTranDtlRID] DEFAULT ((0)),
[wTailTranDtlRID] [bigint] NOT NULL CONSTRAINT [DF_eOfflineTranDtlMapping_wTailTranDtlRID] DEFAULT ((0)),
[wTableName] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wOfflineRID] [bigint] NOT NULL,
[wMappingStr] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wOnlineRID] [bigint] NOT NULL,
[wIsDeleted] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eOfflineTranDtlMapping_wIsDeleted] DEFAULT ('')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eOfflineTranDtlMapping] ADD CONSTRAINT [PK_eOfflineTranDtlMapping] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [IX_eOfflineTranDtlMapping01] ON [dbo].[eOfflineTranDtlMapping] ([wOfflineRID]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [IX_eOfflineTranDtlMapping03] ON [dbo].[eOfflineTranDtlMapping] ([wOnlineRID]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [IX_eOfflineTranDtlMapping02] ON [dbo].[eOfflineTranDtlMapping] ([wTableName], [wMappingStr], [wOfflineRID]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO

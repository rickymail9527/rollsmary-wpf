CREATE TABLE [dbo].[eOfflineTranBatch]
(
[RowID] [bigint] NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eOfflineTranBatch_wStatus] DEFAULT ('O'),
[wOfflineDateTime] [datetime2] NOT NULL CONSTRAINT [DF_eOfflineTranBatch_wOfflineDateTime] DEFAULT ([dbo].[fnUTC8Now]()),
[wStartSyncDateTime] [datetime2] NULL,
[wLastSyncDateTime] [datetime2] NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eOfflineTranBatch] ADD CONSTRAINT [PK_eOfflineTranBatch] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

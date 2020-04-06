CREATE TABLE [dbo].[eOfflineStepLog]
(
[RowID] [bigint] NOT NULL,
[wOfflineStepRID] [bigint] NOT NULL CONSTRAINT [DF_eOfflineStepLog_wOfflineStepRID] DEFAULT ((0)),
[wTranRID] [bigint] NOT NULL CONSTRAINT [DF_eOfflineStepLog_wTranRID] DEFAULT ((0)),
[wCompNo] [int] NOT NULL CONSTRAINT [DF_eOfflineStepLog_wCompNo] DEFAULT ((0)),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eOfflineStepLog_wStatus] DEFAULT (''),
[wParams] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eOfflineStepLog_wParams] DEFAULT (''),
[wUpdDt] [datetime2] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eOfflineStepLog] ADD CONSTRAINT [PK_eOfflineStepLog] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

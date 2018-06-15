CREATE TABLE [dbo].[eOfflineTran]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL CONSTRAINT [DF_eOfflineTran_wCompNo] DEFAULT ((0)),
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eOfflineTran_wCageCodeIn] DEFAULT (''),
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF_eOfflineTran_wCurDateTime] DEFAULT ([dbo].[fnUTC8Now]()),
[wBatchID] [bigint] NOT NULL CONSTRAINT [DF_eOfflLineTran_wBatchID] DEFAULT ((0)),
[wType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eOfflineTran_wType] DEFAULT (''),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eOfflineTran_wStatus] DEFAULT ('O'),
[wGuid] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eOfflineTran_wGuid] DEFAULT (''),
[wIsCompletedTran] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eOfflineTran_wIsCompletedTran] DEFAULT ('')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eOfflineTran] ADD CONSTRAINT [PK_eOfflineTran] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

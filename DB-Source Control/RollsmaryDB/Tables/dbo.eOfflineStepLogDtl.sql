CREATE TABLE [dbo].[eOfflineStepLogDtl]
(
[RowID] [bigint] NOT NULL,
[wOfflineStepLogRID] [bigint] NOT NULL CONSTRAINT [DF_eOfflineStepLogDtl_wOfflineStepLogRID] DEFAULT ((0)),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eOfflineStepLogDtl_wStatus] DEFAULT (''),
[wStartDateTime] [datetime2] NOT NULL,
[wEndDateTime] [datetime2] NOT NULL,
[wRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eOfflineStepLogDtl_wRemark] DEFAULT (''),
[wUpdDt] [datetime2] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eOfflineStepLogDtl] ADD CONSTRAINT [PK_eOfflineStepLogDtl] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

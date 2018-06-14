CREATE TABLE [dbo].[eOfflineTranLog]
(
[RowID] [bigint] NOT NULL,
[wTranRID] [bigint] NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eOfflineTranLog_wStatus] DEFAULT ('O'),
[wStartDateTime] [datetime] NOT NULL CONSTRAINT [DF_eOfflineTranLog_wStartDateTime] DEFAULT ([dbo].[fnUTC8Now]()),
[wEndDateTime] [datetime] NOT NULL CONSTRAINT [DF_eOfflineTranLog_wEndDateTime] DEFAULT ([dbo].[fnUTC8Now]()),
[wRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eOfflineTranLog_wRemark] DEFAULT ('')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eOfflineTranLog] ADD CONSTRAINT [PK_eOfflineTranLog] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

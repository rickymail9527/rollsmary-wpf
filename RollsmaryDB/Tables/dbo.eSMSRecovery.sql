CREATE TABLE [dbo].[eSMSRecovery]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wReferRid] [bigint] NOT NULL CONSTRAINT [DF_Table_1_wRefRID] DEFAULT ((0)),
[wType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurDateTime] [datetime2] NOT NULL,
[wIsRecovered] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSMSRecovery_wIsRecovered] DEFAULT ('N'),
[wRecoverDateTime] [datetime2] NULL,
[wJsonRequest] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSMSRecovery_wJsonRequest] DEFAULT (''),
[wJsonContent] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eSMSRecovery] ADD CONSTRAINT [PK_eSMSRecovery] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

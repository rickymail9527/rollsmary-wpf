CREATE TABLE [dbo].[eActionAffectedTableLog]
(
[wActionSp] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wActionType] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wNonceToken] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRefTableName] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRefRid] [bigint] NOT NULL,
[wType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCrtDt] [datetime2] NOT NULL CONSTRAINT [DF_eActionAffectedTableLog_wCrtDt] DEFAULT ([dbo].[fnUTC8Now]())
) ON [CRM_DATA]
GO
CREATE CLUSTERED INDEX [CI_eActionAffectedTableLog] ON [dbo].[eActionAffectedTableLog] ([wNonceToken]) ON [CRM_DATA]
GO

CREATE TABLE [dbo].[eAppsPushNotificationDtl]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wAppsID] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wDate] [date] NOT NULL,
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF__eAppsPush__wCurD__4DC106D2] DEFAULT ([dbo].[fnUTC8Now]()),
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRegistrationID] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wMessage] [nvarchar] (2000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wPushData] [nvarchar] (2000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus] [char] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eAppsPushNotificationDtl] ADD CONSTRAINT [PK_eAppsPushNotificationDtl] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

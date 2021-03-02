CREATE TABLE [dbo].[FinAppSMSPushNotification]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wSMSGrp] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSMSType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
)
GO
ALTER TABLE [dbo].[FinAppSMSPushNotification] ADD CONSTRAINT [PK__FinAppSM__FFEE745176292F67] PRIMARY KEY CLUSTERED  ([RowID])
GO

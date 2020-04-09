CREATE TABLE [dbo].[eServiceCounterLog]
(
[wCode] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wDateTime] [datetime2] NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[RowId] [bigint] NOT NULL,
[wConterRid] [bigint] NOT NULL CONSTRAINT [DF__eServiceC__wCont__4D56F27E] DEFAULT ((0))
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[eServiceCounterLog] ADD CONSTRAINT [PK__eService__FFEE74316A04FDD9] PRIMARY KEY CLUSTERED  ([RowId]) ON [CRM_DATA]
GO

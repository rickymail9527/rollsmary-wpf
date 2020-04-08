CREATE TABLE [stg].[eBookingMisc]
(
[wBookingRid] [bigint] NOT NULL,
[wLangCd] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wItemCd] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wValue] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL
) ON [CRM_DATA]
GO
ALTER TABLE [stg].[eBookingMisc] ADD CONSTRAINT [PK_eBookingMisc] PRIMARY KEY CLUSTERED  ([wBookingRid], [wLangCd], [wItemCd]) ON [CRM_DATA]
GO
EXEC sp_addextendedproperty N'ms_description', N'記得常用的 detail 內容, 例如客人名', 'SCHEMA', N'stg', 'TABLE', N'eBookingMisc', NULL, NULL
GO

CREATE TABLE [dbo].[eDeptReqRoomFilterLog]
(
[RowID] [bigint] NOT NULL,
[wSPName] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wParams] [nvarchar] (4000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wMD5] [char] (32) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eDeptReqRo__wMD5__07246CB7] DEFAULT (''),
[wResult] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wExpirationDate] [datetime2] NOT NULL,
[wUpdDt] [datetime2] NOT NULL
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[eDeptReqRoomFilterLog] ADD CONSTRAINT [PK__eDeptReq__FFEE7451BAF2C23C] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO

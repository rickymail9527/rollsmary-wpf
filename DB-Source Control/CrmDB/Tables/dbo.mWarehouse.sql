CREATE TABLE [dbo].[mWarehouse]
(
[RowID] [bigint] NOT NULL,
[wDepartmentCode] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCName] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wEName] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCounterRid] [bigint] NOT NULL,
[wIsDefault] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mWareHouse_wStatus] DEFAULT ('A'),
[wCrtDt] [datetime2] NOT NULL,
[wUpdDt] [datetime2] NOT NULL
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[mWarehouse] ADD CONSTRAINT [PK_mWareHouse] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO

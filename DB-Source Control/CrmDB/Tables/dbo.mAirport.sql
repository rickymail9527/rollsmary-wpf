CREATE TABLE [dbo].[mAirport]
(
[RowID] [bigint] NOT NULL,
[wCName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCode] [nvarchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCity] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAirport_wRemark] DEFAULT (N''),
[wSeqNo] [int] NOT NULL,
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAirport_wStatus] DEFAULT ('A'),
[wEName] [varchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[mAirport] ADD CONSTRAINT [PK_mAirport] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO
EXEC sp_addextendedproperty N'MS_Description', N'Refer to LookUp.CITY', 'SCHEMA', N'dbo', 'TABLE', N'mAirport', 'COLUMN', N'wCity'
GO

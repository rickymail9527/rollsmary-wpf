CREATE TABLE [dbo].[eTripCustomActivity]
(
[RowID] [bigint] NOT NULL,
[wActivityTitle] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wActivityLocation] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTripCustomActivity_wStatus] DEFAULT ('A'),
[wRegionCD] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTripCustomActivity_wRegionCD] DEFAULT (''),
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL,
[wRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTripCustomActivity_wRemark] DEFAULT ('')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eTripCustomActivity] ADD CONSTRAINT [PK_eTripCustomActivity] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

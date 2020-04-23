CREATE TABLE [dbo].[mRoute]
(
[RowID] [bigint] NOT NULL,
[wRouteFrom] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mRoute_wRouteFrom] DEFAULT (''),
[wRouteTo] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mRoute_wRouteTo] DEFAULT (''),
[wVehicle] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSeqNo] [int] NOT NULL CONSTRAINT [DF_mRoute_wSeqNo] DEFAULT ((1)),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wIsTwoWay] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mRoute_wIsTwoWay] DEFAULT ('N')
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[mRoute] ADD CONSTRAINT [PK_mRoute] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO

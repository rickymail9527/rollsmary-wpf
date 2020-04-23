CREATE TABLE [dbo].[mRouteDtl]
(
[RowID] [bigint] NOT NULL,
[wRouteRid] [bigint] NOT NULL,
[wCheckPoint] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mRouteDtl_wCheckPoint] DEFAULT (''),
[wIsOneWay] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mRouteDtl_wIsOneWay] DEFAULT ('N'),
[wSeqNo] [int] NOT NULL CONSTRAINT [DF_mRouteDtl_wSeqNo] DEFAULT ((1)),
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[mRouteDtl] ADD CONSTRAINT [PK_mRouteDtl] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[mRouteDtl] WITH NOCHECK ADD CONSTRAINT [FK_mRouteDtl_mRoute] FOREIGN KEY ([wRouteRid]) REFERENCES [dbo].[mRoute] ([RowID])
GO

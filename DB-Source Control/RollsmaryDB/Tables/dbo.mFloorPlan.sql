CREATE TABLE [dbo].[mFloorPlan]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wRefRID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL,
[wType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wName] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wLeft] [int] NOT NULL,
[wTop] [int] NOT NULL,
[wRotation] [int] NOT NULL,
[wStatus] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wWidth] [int] NULL,
[wHeight] [int] NULL,
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL,
[wObjectId] [bigint] NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mFloorPlan_wCageCodeIn] DEFAULT ('')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mFloorPlan] ADD CONSTRAINT [PK_mFloorPlan] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

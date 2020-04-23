CREATE TABLE [dbo].[eProfileAgent_PointSet]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRegionGrp] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCompNo] [int] NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wPointPeriod] [int] NOT NULL CONSTRAINT [DF_eProfileAgent_PointSet_wPointPeriod] DEFAULT ((0)),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eProfileAgent_PointSet_wStatus] DEFAULT ('A'),
[wCreateDt] [datetime2] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wTerminateDt] [datetime2] NULL CONSTRAINT [DF_eProfileAgent_PointSet_wTerminateDt] DEFAULT ([dbo].[fnUTC8Now]()),
[wUpdBy] [bigint] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eProfileAgent_PointSet] ADD CONSTRAINT [PK_eProfileAgent_PointSet] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

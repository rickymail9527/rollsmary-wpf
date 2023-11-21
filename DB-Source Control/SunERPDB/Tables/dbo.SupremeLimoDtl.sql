CREATE TABLE [dbo].[SupremeLimoDtl]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[LimoRid] [bigint] NOT NULL,
[SeqNo] [int] NOT NULL,
[PointName] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Longitude] [numeric] (14, 10) NOT NULL,
[Latitude] [numeric] (14, 10) NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL,
[UpdDT] [datetime2] NOT NULL
)
GO
ALTER TABLE [dbo].[SupremeLimoDtl] ADD CONSTRAINT [PK_SupremeLimoDtl] PRIMARY KEY CLUSTERED ([RowID])
GO

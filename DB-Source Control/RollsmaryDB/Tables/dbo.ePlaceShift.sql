CREATE TABLE [dbo].[ePlaceShift]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wDate] [date] NOT NULL,
[wEndDateTime] [datetime2] NULL,
[wComplete] [smallint] NULL,
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__ePlaceShi__wUpdD__00969F62] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
WITH
(
DATA_COMPRESSION = PAGE
)
GO
ALTER TABLE [dbo].[ePlaceShift] ADD CONSTRAINT [PK_ePlaceShift] PRIMARY KEY NONCLUSTERED  ([RowID]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE CLUSTERED INDEX [PI_ePlaceShift_Clus] ON [dbo].[ePlaceShift] ([wDate], [wCompNo]) WITH (DATA_COMPRESSION = PAGE) ON [OLTP_DFG]
GO

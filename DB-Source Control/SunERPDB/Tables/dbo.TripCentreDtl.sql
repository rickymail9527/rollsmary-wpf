CREATE TABLE [dbo].[TripCentreDtl]
(
[RowID] [bigint] NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_TripCentreDtl_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[TripCentreRID] [bigint] NOT NULL,
[RefTable] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RefRID] [bigint] NOT NULL,
[RefNo] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RecType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_TripCentreDtl_UpdBy] DEFAULT ((0)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_TripCentreDtl_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
)
GO
ALTER TABLE [dbo].[TripCentreDtl] ADD CONSTRAINT [PK_TripCentreDtl] PRIMARY KEY CLUSTERED ([RowID])
GO

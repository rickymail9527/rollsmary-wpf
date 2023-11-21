CREATE TABLE [dbo].[TripCentreLog]
(
[RowID] [bigint] NOT NULL,
[TripCentreRID] [bigint] NOT NULL,
[RefTable] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RefRID] [bigint] NOT NULL,
[RecType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[ItemNameDisplay] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[OldContent] [nvarchar] (2000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[NewContent] [nvarchar] (2000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_TripCentreLog_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[RecSource] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_TripCentreLog_UpdBy] DEFAULT ((0)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_TripCentreLog_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
)
GO
ALTER TABLE [dbo].[TripCentreLog] ADD CONSTRAINT [PK_TripCentreLog] PRIMARY KEY CLUSTERED ([RowID])
GO

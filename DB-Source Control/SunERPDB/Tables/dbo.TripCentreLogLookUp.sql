CREATE TABLE [dbo].[TripCentreLogLookUp]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[TableName] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[ColName] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[ColValue] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Title] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL
)
GO
ALTER TABLE [dbo].[TripCentreLogLookUp] ADD CONSTRAINT [PK_TripCentreLogLookUp] PRIMARY KEY CLUSTERED ([RowID])
GO

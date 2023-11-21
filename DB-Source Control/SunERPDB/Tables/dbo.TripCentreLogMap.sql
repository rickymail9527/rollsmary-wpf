CREATE TABLE [dbo].[TripCentreLogMap]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[TableName] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[ColName] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[ColCName] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[ColType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Unit] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[UnitDivide] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[UnitMultiply] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Seq] [int] NOT NULL,
[RecType] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[IsLookup] [bit] NOT NULL,
[IsHiddenVal] [bit] NOT NULL
)
GO
ALTER TABLE [dbo].[TripCentreLogMap] ADD CONSTRAINT [PK_TripCentreLogMap] PRIMARY KEY CLUSTERED ([RowID])
GO

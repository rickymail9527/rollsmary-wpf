CREATE TABLE [dbo].[PitInfoManagement]
(
[RowID] [bigint] NOT NULL CONSTRAINT [DF_PitInfoManagement_RowID] DEFAULT ((0)),
[CompNo] [int] NOT NULL CONSTRAINT [DF_PitInfoManagement_CompNo] DEFAULT ((0)),
[CageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitInfoManagement_CageCodeIn] DEFAULT (''),
[DocName] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitInfoManagement_DocName] DEFAULT (''),
[DocDesc] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitInfoManagement_DocDesc] DEFAULT (''),
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_PitInfoManagement_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitInfoManagement_RecStatus] DEFAULT ('A'),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_PitInfoManagement_UpdBy] DEFAULT ((0)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_PitInfoManagement_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
)
GO

CREATE TABLE [dbo].[eArchTable]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wDatabase] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSchema] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wTable] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wArchDate] [datetime2] NOT NULL,
[wDuration] [int] NOT NULL CONSTRAINT [DF_eArchTable_wDuration] DEFAULT ((0)),
[wCurrentExecutionDateTime] [datetime2] NOT NULL,
[wNextExecutionDateTime] [datetime2] NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL
) ON [OLTP_DFG]
GO

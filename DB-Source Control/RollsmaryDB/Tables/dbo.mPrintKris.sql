CREATE TABLE [dbo].[mPrintKris]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wCompGroupID] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCompNo] [int] NOT NULL,
[wLineGrp] [nvarchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wTableName] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wFieldName] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wLeft] [int] NOT NULL,
[wTop] [int] NOT NULL,
[wIsHeader] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wWidth] [int] NULL,
[wHeight] [int] NULL,
[wFontSize] [int] NULL,
[wConverter] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wConverterParam] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wStringFormat] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL
) ON [OLTP_DFG]
GO

CREATE TABLE [dbo].[mPrintoutAlign]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wCompGroupID] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCompNo] [int] NOT NULL,
[wLineGrp] [nvarchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wTableName] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wFieldName] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wLeft] [int] NOT NULL,
[wTop] [int] NOT NULL,
[wIsHeader] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mPrintout__wIsHe__415B2FED] DEFAULT ('N'),
[wWidth] [int] NULL CONSTRAINT [DF__mPrintout__wWidt__424F5426] DEFAULT ((0)),
[wHeight] [int] NULL CONSTRAINT [DF__mPrintout__wHeig__4343785F] DEFAULT ((0)),
[wFontSize] [int] NULL CONSTRAINT [DF__mPrintout__wFont__44379C98] DEFAULT ((0)),
[wConverter] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wConverterParam] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wStringFormat] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mPrintoutAlign_wCageCodeIn] DEFAULT ('')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mPrintoutAlign] ADD CONSTRAINT [mPrintoutAlign_pk] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

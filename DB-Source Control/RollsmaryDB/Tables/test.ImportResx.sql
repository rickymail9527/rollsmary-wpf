CREATE TABLE [test].[ImportResx]
(
[ResxName] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_test.ImportResx_ResxName] DEFAULT (''),
[ResxValue] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_test.ImportResx_ResxValue] DEFAULT ('')
) ON [OLTP_DFG] TEXTIMAGE_ON [OLTP_DFG]
GO

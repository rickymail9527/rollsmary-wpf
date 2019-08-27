CREATE TABLE [qa].[mUnitTest_Old]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wNamespace] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mUnitTest_wNameSpace] DEFAULT (''),
[wModule] [varchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mUnitTest_wModule] DEFAULT (''),
[wVersion] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mUnitTest_wVersion] DEFAULT (''),
[wFunctionName] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mUnitTest_wFunctionName] DEFAULT (''),
[wEnvironment] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mUnitTest_wEnvironment] DEFAULT ('COMMON'),
[wInputJson] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mUnitTest_wInputJson] DEFAULT (''),
[wResultJson] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mUnitTest_wResultJson] DEFAULT (''),
[wMaxSec] [int] NOT NULL CONSTRAINT [DF_mUnitTest_wMaxSec] DEFAULT ((0)),
[wIsCoreCase] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF_mUnitTest_wIsCoreCase] DEFAULT ('N'),
[wResultCode] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mUnitTest_wResultCode] DEFAULT ('0'),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mUnitTest_wStatus] DEFAULT ('A'),
[wType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mUnitTest_wType] DEFAULT (''),
[wSeq] [int] NOT NULL CONSTRAINT [DF_mUnitTest_wSeq] DEFAULT ((0)),
[wDesc] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mUnitTest_wDesc] DEFAULT (''),
[wRemark] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mUnitTest_wRemark] DEFAULT (''),
[wExpectTestResult] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mUnitTest_wExpectTestResult] DEFAULT ('')
) ON [PRIMARY]
GO
ALTER TABLE [qa].[mUnitTest_Old] ADD CONSTRAINT [PK_mUnitTest] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO

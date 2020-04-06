CREATE TABLE [qaTest].[zKeep_UnitTest20190327]
(
[RowID] [bigint] NOT NULL,
[wNamespace] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wModule] [varchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wVersion] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wFunctionName] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wEnvironment] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wInputJson] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wResultJson] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wMaxSec] [int] NOT NULL,
[wIsCoreCase] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wResultCode] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSeq] [int] NOT NULL,
[wDesc] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRemark] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL
) ON [PRIMARY]
GO

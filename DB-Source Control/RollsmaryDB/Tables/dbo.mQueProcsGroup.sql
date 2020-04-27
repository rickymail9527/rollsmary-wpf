CREATE TABLE [dbo].[mQueProcsGroup]
(
[wGroupCode] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wProcsType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mQueProcs__wStat__766A4FC1] DEFAULT ('A'),
[wProcsTypeDesc] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__mQueProcs__wUpdD__775E73FA] DEFAULT (getdate())
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mQueProcsGroup] ADD CONSTRAINT [PK_wProcsType] PRIMARY KEY CLUSTERED  ([wProcsType]) ON [OLTP_DFG]
GO

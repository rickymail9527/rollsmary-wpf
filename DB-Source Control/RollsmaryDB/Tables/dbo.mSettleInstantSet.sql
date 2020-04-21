CREATE TABLE [dbo].[mSettleInstantSet]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wCompNo] [int] NULL,
[wType] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wItemCode] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wDesc] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wValue] [varchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wOption] [varchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wLvlAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wIsEditByUser] [smallint] NULL,
[wOptValue] [varchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSettleType] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF_mSettleInstantSet_wSettleType] DEFAULT (''),
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__mSettleIn__wUpdD__063A6A1F] DEFAULT ([dbo].[fnUTC8Now]()),
[wOptType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wOtherValue] [varchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mSettleInstantSet] ADD CONSTRAINT [mSettleInstantSet_pk] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

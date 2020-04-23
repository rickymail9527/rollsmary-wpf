CREATE TABLE [dbo].[eCounterLog]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL CONSTRAINT [DF_eCounterLog_wCompNo] DEFAULT ((0)),
[wDeptCd] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wUserRid] [bigint] NOT NULL,
[wType] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRelateAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRelatePersonRid] [bigint] NULL,
[wTitle] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wContent] [nvarchar] (4000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wDateTime] [datetime] NOT NULL,
[wIsImportant] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eCounterL__wIsIm__0A000E0B] DEFAULT ('N'),
[wIsProcessed] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eCounterL__wIsPr__0AF43244] DEFAULT ('N'),
[wIsClosed] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eCounterL__wIsCl__5BC376B8] DEFAULT ('N'),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eCounterL__wStat__0BE8567D] DEFAULT ('A'),
[wCrtDt] [datetime2] NOT NULL CONSTRAINT [DF__eCounterL__wCrtD__0CDC7AB6] DEFAULT (getdate()),
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__eCounterL__wUpdD__0DD09EEF] DEFAULT (getdate()),
[wUpdBy] [bigint] NOT NULL,
[wCounterRid] [bigint] NOT NULL CONSTRAINT [DF_eCounterLog_wCounterRid] DEFAULT ((0))
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[eCounterLog] ADD CONSTRAINT [PK__eCounter__FFEE7451AB14BFBF] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO

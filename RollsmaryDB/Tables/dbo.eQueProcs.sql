CREATE TABLE [dbo].[eQueProcs]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NULL,
[wProcsType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSpName] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSpParam] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wStatus] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eQueProcs__wStat__1D3212B9] DEFAULT ('O'),
[wCrtDt] [datetime2] NULL CONSTRAINT [DF__eQueProcs__wCrtD__1E2636F2] DEFAULT ([dbo].[fnUTC8Now]()),
[wCrtBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL,
[wUpdBy] [bigint] NULL,
[wResponse] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wPriority] [int] NOT NULL CONSTRAINT [DF__eQueProcs__wPrio__2AF88430] DEFAULT ((5))
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
ALTER TABLE [dbo].[eQueProcs] ADD CONSTRAINT [PK__eQueProc__FFEE745187F9B8F9] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO

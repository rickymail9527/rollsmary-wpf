CREATE TABLE [dbo].[eQueProcsDone]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wCompNo] [int] NULL,
[wProcsType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSpName] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSpParam] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wStatus] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eQueProcs__wStat__7BB77E15] DEFAULT ('O'),
[wCrtDt] [datetime2] NULL CONSTRAINT [DF__eQueProcs__wCrtD__7CABA24E] DEFAULT ([dbo].[fnUTC8Now]()),
[wCrtBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL,
[wUpdBy] [bigint] NULL,
[wOrigRowID] [bigint] NOT NULL,
[wResponse] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wPriority] [int] NOT NULL CONSTRAINT [DF__eQueProcs__wPrio__7D9FC687] DEFAULT ((5))
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eQueProcsDone] ADD CONSTRAINT [PK__eQueProc__FFEE7451AA6C7C94] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

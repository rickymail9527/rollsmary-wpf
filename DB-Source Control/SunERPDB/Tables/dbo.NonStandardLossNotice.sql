CREATE TABLE [dbo].[NonStandardLossNotice]
(
[RowID] [bigint] NOT NULL,
[CompNo] [int] NOT NULL,
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RefNo] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Title] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Reason] [nvarchar] (4000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RecType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RecDate] [date] NULL,
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL,
[CrtBy] [bigint] NOT NULL,
[UpdDT] [datetime2] NOT NULL,
[UpdBy] [bigint] NOT NULL,
[SubmittedDT] [datetime2] NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[NonStandardLossNotice] ADD CONSTRAINT [PK__NonStand__FFEE7451AEE3EB10] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

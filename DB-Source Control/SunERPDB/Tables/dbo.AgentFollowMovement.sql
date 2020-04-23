CREATE TABLE [dbo].[AgentFollowMovement]
(
[RowID] [bigint] NOT NULL,
[DeptRID] [bigint] NOT NULL,
[ExportPDFVersion] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[ExportPDFDate] [datetime2] NULL,
[ExportPDFBy] [bigint] NULL,
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[ApproveStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Status] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CrtBy] [bigint] NOT NULL,
[CrtDt] [datetime2] NOT NULL,
[UpdBy] [bigint] NOT NULL,
[UpdDt] [datetime2] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[AgentFollowMovement] ADD CONSTRAINT [PK__AgentFol__FFEE7451B8B7FDBA] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

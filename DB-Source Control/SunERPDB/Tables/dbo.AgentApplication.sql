CREATE TABLE [dbo].[AgentApplication]
(
[RowID] [bigint] NOT NULL,
[AppRID] [bigint] NOT NULL,
[RefNo] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RecType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[SubRecType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL,
[CreatedBy] [bigint] NOT NULL,
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[AppliedReason] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[ExaminedReason] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[ExaminedDt] [datetime2] NULL,
[ExaminedBy] [bigint] NULL,
[UpdDt] [datetime2] NOT NULL,
[UpdBy] [bigint] NOT NULL,
[AppliedDt] [datetime2] NULL,
[AppliedBy] [bigint] NULL,
[DeptRemark] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[DeptBy] [bigint] NULL,
[DeptDt] [datetime2] NULL,
[NoticeGrp] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
)
GO
ALTER TABLE [dbo].[AgentApplication] ADD PRIMARY KEY CLUSTERED ([RowID])
GO
CREATE NONCLUSTERED INDEX [PI_AgentApplication_01] ON [dbo].[AgentApplication] ([AppRID], [RecType])
GO

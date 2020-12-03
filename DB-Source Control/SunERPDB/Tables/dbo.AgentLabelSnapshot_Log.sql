CREATE TABLE [dbo].[AgentLabelSnapshot_Log]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[LabelCode] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_AgentLabelSnapshot_Log_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_AgentLabelSnapshot_Log_UpdBy] DEFAULT ((1000000000)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_AgentLabelSnapshot_Log_UpdDT] DEFAULT ([dbo].[fnUTC8Now]()),
[RecStatus] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL
)
GO
ALTER TABLE [dbo].[AgentLabelSnapshot_Log] ADD CONSTRAINT [PK_AgentLabelSnapshot_Log] PRIMARY KEY CLUSTERED  ([RowID])
GO

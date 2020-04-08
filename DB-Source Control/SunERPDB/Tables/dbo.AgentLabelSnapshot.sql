CREATE TABLE [dbo].[AgentLabelSnapshot]
(
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[LabelCode] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF__AgentLabe__CrtTi__6E6DCD86] DEFAULT ([dbo].[fnUTC8Now]()),
[LabelCount] [int] NOT NULL CONSTRAINT [DF_AgentLabelSnapshot_LabelCount] DEFAULT ((-1))
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[AgentLabelSnapshot] ADD CONSTRAINT [AgentLabelSnapshot_pk] PRIMARY KEY CLUSTERED  ([AgentCodeIn], [LabelCode]) ON [OLTP_DFG]
GO

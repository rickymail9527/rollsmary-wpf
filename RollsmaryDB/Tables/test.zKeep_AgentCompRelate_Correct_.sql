CREATE TABLE [test].[zKeep_AgentCompRelate_Correct_]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wShareGrp] [nvarchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF_AgentCompRelate_Correct_wShareGep] DEFAULT (''),
[wAgentLevel] [int] NULL,
[wCompNo] [int] NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wIsCompRelate] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__AgentComp__wIsCo__3E61F50D] DEFAULT (''),
[wAgentCodeIn_CompRelate] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__AgentComp__wAgen__3F561946] DEFAULT (''),
[wIsCompRelate_New] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__AgentComp__wIsCo__404A3D7F] DEFAULT (''),
[wAgentCodeIn_CompRelate_New] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__AgentComp__wAgen__413E61B8] DEFAULT (''),
[wIsNeedHandle] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentCompRelate_Correct_wIsNeedHolder] DEFAULT ('Y'),
[wActionStatus] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentCompRelate_Correct_wAction_Status] DEFAULT ('')
) ON [OLTP_DFG]
GO
ALTER TABLE [test].[zKeep_AgentCompRelate_Correct_] ADD CONSTRAINT [PK__AgentCom__A23A7F576B1977F5] PRIMARY KEY CLUSTERED  ([wAgentCodeIn]) ON [OLTP_DFG]
GO

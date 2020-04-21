CREATE TABLE [test].[mAgentMD_Follow12680]
(
[wAgentCode_Old] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAgentCode] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCName] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wTeamName] [nvarchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wUsrName] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wUsrId] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wUsrRid] [bigint] NULL,
[wDeptRid] [bigint] NULL,
[wTeamRid] [bigint] NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [test].[mAgentMD_Follow12680] ADD CONSTRAINT [PK_mAgentMD_Follow12680] PRIMARY KEY CLUSTERED  ([wAgentCode_Old], [wCName]) ON [OLTP_DFG]
GO

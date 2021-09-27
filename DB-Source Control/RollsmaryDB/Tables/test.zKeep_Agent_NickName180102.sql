CREATE TABLE [test].[zKeep_Agent_NickName180102]
(
[wAgentCode] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAgentCode_Old] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAgentCode_Display] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAgentName] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wNickName_Org] [nvarchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wNickName_New] [nvarchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [OLTP_DFG]
GO

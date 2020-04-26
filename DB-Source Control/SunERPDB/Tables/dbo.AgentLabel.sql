CREATE TABLE [dbo].[AgentLabel]
(
[LabelCode] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentLabel_Code] DEFAULT (''),
[LabelTitle] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentLabel_Title] DEFAULT (''),
[BackgroundColor] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentLabel_BackgroundColor] DEFAULT (''),
[FontColor] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentLabel_FontColor] DEFAULT (''),
[SeqNo] [int] NOT NULL CONSTRAINT [DF_AgentLabel_SeqNo] DEFAULT ((0)),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentLabel_RecStatus] DEFAULT ('A')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[AgentLabel] ADD CONSTRAINT [PK_AgentLabel] PRIMARY KEY CLUSTERED  ([LabelCode]) ON [OLTP_DFG]
GO

CREATE TABLE [dbo].[mAgentLabel]
(
[wLang] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentLabel_wLang] DEFAULT (''),
[wDepartmentCD] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wLineGrp] [nvarchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wLabelCode] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentLabel_wLabelCode] DEFAULT (''),
[wSeqNo] [int] NOT NULL CONSTRAINT [DF_mAgentLabel_wSeqNo] DEFAULT ((0)),
[wLabelTitle] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentLabel_wLabelTitle] DEFAULT (N''),
[wBackGroundColorA] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentLabel_wColorA] DEFAULT (''),
[wBackGroundColorB] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentLabel_wColorA1] DEFAULT (''),
[wForeGroundColor] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentLabel_wForeGroundColor] DEFAULT ('')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mAgentLabel] ADD CONSTRAINT [PK_mAgentLabel_1] PRIMARY KEY CLUSTERED  ([wLang], [wDepartmentCD], [wLineGrp], [wLabelCode]) ON [OLTP_DFG]
GO

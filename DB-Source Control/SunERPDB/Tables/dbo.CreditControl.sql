CREATE TABLE [dbo].[CreditControl]
(
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF__CreditCon__CrtTi__49466A78] DEFAULT ([dbo].[fnUTC8Now]()),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CrtBy] [bigint] NOT NULL,
[Remark] [nvarchar] (3000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditControl_Remark] DEFAULT (''),
[Summary] [nvarchar] (3000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditControl_Summary] DEFAULT (''),
[UpdBy] [bigint] NOT NULL,
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF__CreditCon__UpdDT__4A3A8EB1] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[CreditControl] ADD CONSTRAINT [PK__CreditCo__4897B08039E521DF] PRIMARY KEY CLUSTERED  ([AgentCodeIn]) ON [OLTP_DFG]
GO

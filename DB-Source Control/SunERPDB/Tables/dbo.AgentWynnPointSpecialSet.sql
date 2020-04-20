CREATE TABLE [dbo].[AgentWynnPointSpecialSet]
(
[RowID] [bigint] NOT NULL,
[CompNo] [int] NOT NULL CONSTRAINT [DF_AgentWynnPointSpecialSet_CompNo] DEFAULT ((0)),
[CageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentWynnPointSpecialSet_CageCodeIn] DEFAULT (''),
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_AgentWynnPointSpecialSet_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[CrtBy] [bigint] NOT NULL CONSTRAINT [DF_AgentWynnPointSpecialSet_CrtBy] DEFAULT ((0)),
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentWynnPointSpecialSet_AgentCodeIn] DEFAULT (''),
[RecStatus] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentWynnPointSpecialSet_RecStatus] DEFAULT (''),
[EffectYearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentWynnPointSpecialSet_EffectYearMth] DEFAULT (''),
[ExpiredYearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentWynnPointSpecialSet_ExpiredYearMth] DEFAULT (''),
[Remark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentWynnPointSpecialSet_Remark] DEFAULT (''),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_AgentWynnPointSpecialSet_UpdBy] DEFAULT ((0)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_AgentWynnPointSpecialSet_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[AgentWynnPointSpecialSet] ADD CONSTRAINT [PK_AgentWynnPointSpecialSet] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

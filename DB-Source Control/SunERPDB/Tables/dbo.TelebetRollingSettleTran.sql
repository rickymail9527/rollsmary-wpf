CREATE TABLE [dbo].[TelebetRollingSettleTran]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[PitDate] [date] NOT NULL,
[PitYear] [varchar] (4) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_TelebetRollingSettleTran_PitYear] DEFAULT (''),
[PitMonth] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_TelebetRollingSettleTran_PitMonth] DEFAULT (''),
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RollingCommission] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_TelebetRollingSettleTran_RollingCommission] DEFAULT ((0)),
[UUID] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_TelebetRollingSettleTran_UUID] DEFAULT (''),
[SysStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_TelebetRollingSettleTran_SysStatus] DEFAULT ('O'),
[UpdBy] [bigint] NOT NULL,
[UpdDT] [datetime2] NOT NULL
)
GO
ALTER TABLE [dbo].[TelebetRollingSettleTran] ADD CONSTRAINT [PK_TelebetRollingSettleTran] PRIMARY KEY CLUSTERED ([RowID])
GO

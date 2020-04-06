CREATE TABLE [dbo].[PokerSession]
(
[RowID] [bigint] NOT NULL,
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[AppName] [varchar] (24) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[ExtToken] [varchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[IpAddr] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[UpdBy] [bigint] NOT NULL,
[UpdDT] [datetime2] NOT NULL,
[VoidBy] [bigint] NULL,
[VoidDT] [datetime2] NULL,
[UserType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[UsrRID] [bigint] NOT NULL CONSTRAINT [DF__PokerSess__UsrRI__43794DE0] DEFAULT ((0))
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[PokerSession] ADD CONSTRAINT [PK_PokerSession] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

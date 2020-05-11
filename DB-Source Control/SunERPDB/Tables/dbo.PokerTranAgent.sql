CREATE TABLE [dbo].[PokerTranAgent]
(
[RowID] [bigint] NOT NULL,
[PokaiAppPlayerRID] [varchar] (36) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[PokerTranRID] [bigint] NOT NULL,
[PokerTranRefNo] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CapitalAmt] [numeric] (18, 4) NOT NULL,
[ChipAmt] [numeric] (18, 4) NOT NULL,
[TableChipAmt] [numeric] (18, 4) NOT NULL,
[WinLossAmt] [numeric] (18, 4) NOT NULL,
[StartDT] [datetime2] NULL,
[EndDT] [datetime2] NULL,
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PokerTranAgent_RecStatus] DEFAULT ('A'),
[RecStage] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CompCommRate] [numeric] (18, 4) NOT NULL,
[AgentCommRate] [numeric] (18, 4) NOT NULL,
[IsOwner] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CrtBy] [bigint] NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL,
[UpdBy] [bigint] NOT NULL,
[UpdDT] [datetime2] NOT NULL,
[AuthAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[SysRemark] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PokerTranAgent_SysRemark] DEFAULT (''),
[SMSRemark] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PokerTranAgent_SMSRemark] DEFAULT ('')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[PokerTranAgent] ADD CONSTRAINT [PK_PokerTranAgent] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

CREATE TABLE [dbo].[PokerTranCapital]
(
[RowID] [bigint] NOT NULL CONSTRAINT [DF_PokerTranCapital_RowID] DEFAULT ((0)),
[PokerTranRID] [bigint] NOT NULL CONSTRAINT [DF_PokerTranCapital_PokerTranRID] DEFAULT ((0)),
[PokerTranAgentRID] [bigint] NOT NULL,
[SeqNo] [int] NOT NULL CONSTRAINT [DF_PokerTranCapital_SeqNo] DEFAULT ((0)),
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_PokerTranCapital_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[RecType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PokerTranCapital_RecType] DEFAULT (''),
[LeaveAction] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PokerTranCapital_Action] DEFAULT (''),
[Amt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_PokerTranCapital_Amt] DEFAULT ((0)),
[AmtType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PokerTranCapital_AmtType] DEFAULT (''),
[IsAddCapital] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PokerTranCapital_IsAddCapital] DEFAULT (''),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PokerTranCapital_RecStatus] DEFAULT ('A'),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_PokerTranCapital_UpdBy] DEFAULT ((0)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_PokerTranCapital_UpdDT] DEFAULT ([dbo].[fnUTC8Now]()),
[VoidBy] [bigint] NOT NULL CONSTRAINT [DF_PokerTranCapital_VoidBy] DEFAULT ((0)),
[VoidDT] [datetime2] NULL CONSTRAINT [DF_PokerTranCapital_VoidDT] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[PokerTranCapital] ADD CONSTRAINT [PK_PokerTranCapital] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

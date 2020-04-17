CREATE TABLE [dbo].[PokerInsuranceTran]
(
[RowID] [bigint] NOT NULL,
[PokerTranRID] [bigint] NOT NULL,
[PokerTranRefNo] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[SeqNo] [int] NOT NULL,
[CapitalChipAmt] [numeric] (18, 4) NOT NULL,
[SysBalChipAmt] [numeric] (18, 4) NOT NULL,
[BalChipAmt] [numeric] (18, 4) NOT NULL,
[WinLossAmt] [numeric] (18, 4) NOT NULL,
[StartDT] [datetime2] NOT NULL,
[EndDT] [datetime2] NULL,
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[UpdBy] [bigint] NOT NULL,
[UpdDT] [datetime2] NOT NULL,
[CrtBy] [bigint] NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[PokerInsuranceTran] ADD CONSTRAINT [PK_PokerInsuranceTran] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

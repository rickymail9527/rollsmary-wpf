CREATE TABLE [dbo].[eCompWinLossTranDtl]
(
[RowID] [bigint] NOT NULL,
[wCompWLTranRowID] [bigint] NOT NULL,
[wCompName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF__eCompWinL__wCurD__4BC54675] DEFAULT ([dbo].[fnUTC8Now]()),
[wChipType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eCompWinL__wChip__4CB96AAE] DEFAULT ('A'),
[wWinLossAmt] [numeric] (18, 4) NOT NULL,
[wBuyChipAmt] [numeric] (18, 4) NOT NULL,
[wRollingAmt] [numeric] (18, 4) NOT NULL,
[wCasinoWinLossAmt] [numeric] (18, 4) NOT NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eCompWinL__wCurr__4DAD8EE7] DEFAULT ('HKD'),
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__eCompWinL__wUpdD__4EA1B320] DEFAULT ([dbo].[fnUTC8Now]())
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[eCompWinLossTranDtl] ADD CONSTRAINT [PK_eCompWinLossTranDtl] PRIMARY KEY NONCLUSTERED  ([RowID]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE CLUSTERED INDEX [CI_CompWLTranRowID] ON [dbo].[eCompWinLossTranDtl] ([wCompWLTranRowID]) ON [PRIMARY]
GO

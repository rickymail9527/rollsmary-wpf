CREATE TABLE [dbo].[eCompWinLossTranDtl]
(
[RowID] [bigint] NOT NULL,
[wCompWLTranRowID] [bigint] NOT NULL,
[wCompName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF__eCompWinL__wCurD__7C088B1D] DEFAULT ([dbo].[fnUTC8Now]()),
[wChipType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eCompWinL__wChip__7CFCAF56] DEFAULT ('A'),
[wWinLossAmt] [numeric] (18, 4) NOT NULL,
[wBuyChipAmt] [numeric] (18, 4) NOT NULL,
[wRollingAmt] [numeric] (18, 4) NOT NULL,
[wCasinoWinLossAmt] [numeric] (18, 4) NOT NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eCompWinL__wCurr__7DF0D38F] DEFAULT ('HKD'),
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__eCompWinL__wUpdD__7EE4F7C8] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eCompWinLossTranDtl] ADD CONSTRAINT [PK_eCompWinLossTranDtl] PRIMARY KEY NONCLUSTERED  ([RowID]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE CLUSTERED INDEX [CI_CompWLTranRowID] ON [dbo].[eCompWinLossTranDtl] ([wCompWLTranRowID]) ON [OLTP_DFG]
GO

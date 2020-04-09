CREATE TABLE [dbo].[eCompWinLossTran]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL CONSTRAINT [DF__eCompWinL__wComp__01C16473] DEFAULT ((0)),
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF__eCompWinL__wCurD__03A9ACE5] DEFAULT ([dbo].[fnUTC8Now]()),
[wDate] [date] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__eCompWinL__wUpdD__049DD11E] DEFAULT ([dbo].[fnUTC8Now]()),
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eCompWinLossTran_wCageCodeIn] DEFAULT ('')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eCompWinLossTran] ADD CONSTRAINT [PK_eCompWinLossTran] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

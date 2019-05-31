CREATE TABLE [dbo].[eCompWinLossTran]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL CONSTRAINT [DF__eCompWinL__wComp__460C6D1F] DEFAULT ((0)),
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF__eCompWinL__wCurD__47F4B591] DEFAULT ([dbo].[fnUTC8Now]()),
[wDate] [date] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__eCompWinL__wUpdD__48E8D9CA] DEFAULT ([dbo].[fnUTC8Now]()),
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eCompWinLossTran_wCageCodeIn] DEFAULT ('')
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[eCompWinLossTran] ADD CONSTRAINT [PK_eCompWinLossTran] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO

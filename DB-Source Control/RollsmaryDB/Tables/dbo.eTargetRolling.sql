CREATE TABLE [dbo].[eTargetRolling]
(
[RowID] [bigint] NOT NULL,
[wYearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCompNo] [int] NOT NULL,
[wTargetAmt] [decimal] (18, 4) NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eTargetRo__wStat__47DFA6F8] DEFAULT ('A'),
[wUpdBy] [bigint] NOT NULL CONSTRAINT [DF__eTargetRo__wUpdB__48D3CB31] DEFAULT ((0)),
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__eTargetRo__wUpdD__49C7EF6A] DEFAULT ([dbo].[fnUTC8Now]()),
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTargetRolling_wCageCodeIn] DEFAULT ('')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eTargetRolling] ADD CONSTRAINT [PK_eTargetRolling] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

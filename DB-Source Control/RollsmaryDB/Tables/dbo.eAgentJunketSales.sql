CREATE TABLE [dbo].[eAgentJunketSales]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL,
[wJunketID] [bigint] NOT NULL CONSTRAINT [DF__eAgentJun__wJunk__369E75AF] DEFAULT ((0)),
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wYearMth] [char] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRolling] [numeric] (22, 4) NOT NULL CONSTRAINT [DF__eAgentJun__wRoll__379299E8] DEFAULT ((0)),
[wWinLoss] [numeric] (22, 4) NOT NULL CONSTRAINT [DF__eAgentJun__wWinL__3886BE21] DEFAULT ((0)),
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__eAgentJun__wUpdD__397AE25A] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eAgentJunketSales] ADD CONSTRAINT [PK__eAgentJu__FFEE7451D5DC0E6B] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

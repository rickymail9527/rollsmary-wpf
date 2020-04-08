CREATE TABLE [dbo].[eAgentJunketSales]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL,
[wJunketID] [bigint] NOT NULL CONSTRAINT [DF__eAgentJun__wJunk__592897DD] DEFAULT ((0)),
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wYearMth] [char] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRolling] [numeric] (22, 4) NOT NULL CONSTRAINT [DF__eAgentJun__wRoll__5A1CBC16] DEFAULT ((0)),
[wWinLoss] [numeric] (22, 4) NOT NULL CONSTRAINT [DF__eAgentJun__wWinL__5B10E04F] DEFAULT ((0)),
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__eAgentJun__wUpdD__5C050488] DEFAULT ([dbo].[fnUTC8Now]())
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[eAgentJunketSales] ADD CONSTRAINT [PK__eAgentJu__FFEE7451AE2871BD] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO

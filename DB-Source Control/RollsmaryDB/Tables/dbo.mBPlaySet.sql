CREATE TABLE [dbo].[mBPlaySet]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wCompNo] [int] NOT NULL,
[wYearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCapitalType] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCustType] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAgentRatio] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_mBPlaySet_wAgentRatio] DEFAULT ((0)),
[wShareRatio] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_mBPlaySet_wShareRatio] DEFAULT ((0)),
[wCommRate] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_mBPlaySet_wCommRate] DEFAULT ((0)),
[wEffectDate] [datetime2] NOT NULL,
[wExpireDate] [datetime2] NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__mBPlaySet__wUpdD__30B91D22] DEFAULT ([dbo].[fnUTC8Now]()),
[wForeignType] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wForeignCommRate] [numeric] (18, 4) NULL CONSTRAINT [DF_mBPlaySet_wForeignCommRate] DEFAULT ((0)),
[wPlayType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wChipCode] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wConsumeRate] [numeric] (18, 4) NULL,
[wIsDiffRate] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mBPlaySet_wIsDiffRate] DEFAULT ('N')
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[mBPlaySet] ADD CONSTRAINT [PK_mBPlaySet] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
EXEC sp_addextendedproperty N'MS_Description', N'股東,代理匯率差', 'SCHEMA', N'dbo', 'TABLE', N'mBPlaySet', 'COLUMN', N'wIsDiffRate'
GO
EXEC sp_addextendedproperty N'MS_Description', N'週期', 'SCHEMA', N'dbo', 'TABLE', N'mBPlaySet', 'COLUMN', N'wYearMth'
GO

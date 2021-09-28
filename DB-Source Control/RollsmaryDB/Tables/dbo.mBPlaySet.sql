CREATE TABLE [dbo].[mBPlaySet]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wCompNo] [int] NOT NULL,
[wCapitalType] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCustType] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAgentRatio] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__mBPlaySet__wAgen__5C793A7D] DEFAULT ((0)),
[wShareRatio] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__mBPlaySet__wShar__5D6D5EB6] DEFAULT ((0)),
[wCommRate] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__mBPlaySet__wComm__5E6182EF] DEFAULT ((0)),
[wEffectDate] [datetime2] NOT NULL,
[wExpireDate] [datetime2] NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__mBPlaySet__wUpdD__5F55A728] DEFAULT ([dbo].[fnUTC8Now]()),
[wForeignType] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wForeignCommRate] [numeric] (18, 4) NULL CONSTRAINT [DF__mBPlaySet__wFore__6049CB61] DEFAULT ((0)),
[wPlayType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wChipCode] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wConsumeRate] [numeric] (18, 4) NULL,
[wIsDiffRate] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mBPlaySet_wIsDiffRate] DEFAULT ('N'),
[wYearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mBPlaySet] ADD CONSTRAINT [PK_mBPlaySet] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

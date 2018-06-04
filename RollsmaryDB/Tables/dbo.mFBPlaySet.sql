CREATE TABLE [dbo].[mFBPlaySet]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wCompNo] [int] NOT NULL,
[wCapitalType] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCustType] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAgentRatio] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_mFBPlaySet_wAgentRatio] DEFAULT ((0)),
[wShareRatio] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_mFBPlaySet_wShareRatio] DEFAULT ((0)),
[wCommRate] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_mFBPlaySet_wCommRate] DEFAULT ((0)),
[wEffectDate] [datetime2] NOT NULL,
[wExpireDate] [datetime2] NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__mFBPlaySe__wUpdD__7B1C2680] DEFAULT ([dbo].[fnUTC8Now]())
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[mFBPlaySet] ADD CONSTRAINT [PK_mFBPlaySet] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO

CREATE TABLE [dbo].[mFBPlaySet]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wCompNo] [int] NOT NULL,
[wCapitalType] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCustType] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAgentRatio] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__mFBPlaySe__wAgen__63B047F1] DEFAULT ((0)),
[wShareRatio] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__mFBPlaySe__wShar__64A46C2A] DEFAULT ((0)),
[wCommRate] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__mFBPlaySe__wComm__65989063] DEFAULT ((0)),
[wEffectDate] [datetime2] NOT NULL,
[wExpireDate] [datetime2] NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__mFBPlaySe__wUpdD__668CB49C] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mFBPlaySet] ADD CONSTRAINT [PK_mFBPlaySet] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

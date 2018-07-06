CREATE TABLE [dbo].[mForeignGameSite]
(
[RowID] [bigint] NOT NULL,
[wGameSiteCode] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wMinBet] [numeric] (18, 4) NULL CONSTRAINT [DF__mForeignG__wMinB__311B71DA] DEFAULT ((0)),
[wMaxBet] [numeric] (18, 4) NULL CONSTRAINT [DF__mForeignG__wMaxB__30274DA1] DEFAULT ((0)),
[wRemark] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCreateDateTime] [datetime2] NULL,
[wTerminatedDateTime] [datetime2] NULL,
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__mForeignG__wUpdD__7DF8932B] DEFAULT ([dbo].[fnUTC8Now]()),
[wCapitalFxRate] [numeric] (12, 6) NOT NULL CONSTRAINT [DF__mForeignG__wCapi__7858C121] DEFAULT ((1)),
[wCapitalFxRateDiv] [numeric] (12, 6) NOT NULL CONSTRAINT [DF__mForeignG__wCapi__794CE55A] DEFAULT ((1)),
[wCustFxRate] [numeric] (12, 6) NOT NULL CONSTRAINT [DF__mForeignG__wCust__2219F0C3] DEFAULT ((0)),
[wCustFxRateDiv] [numeric] (12, 6) NOT NULL CONSTRAINT [DF__mForeignG__wCust__230E14FC] DEFAULT ((0))
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[mForeignGameSite] ADD CONSTRAINT [PK_mForeignGameSite] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO

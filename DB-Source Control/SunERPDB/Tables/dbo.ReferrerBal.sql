CREATE TABLE [dbo].[ReferrerBal]
(
[ReferrerProfileRID] [bigint] NOT NULL,
[CurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[ChipAmt] [numeric] (18, 4) NOT NULL
)
GO
ALTER TABLE [dbo].[ReferrerBal] ADD CONSTRAINT [PK_ReferrerBal] PRIMARY KEY CLUSTERED ([ReferrerProfileRID], [CurrCode])
GO

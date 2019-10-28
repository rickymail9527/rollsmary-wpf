CREATE TABLE [dbo].[mAgentIOU]
(
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRefNo] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCompNo] [int] NOT NULL CONSTRAINT [DF__mAgentIOU__wComp__28E487DE] DEFAULT ((0)),
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentIOU_wCageCodeIn] DEFAULT (''),
[wCurDateTime] [datetime2] NOT NULL,
[wCheckOutDateTime] [datetime2] NULL,
[wCurrCode] [char] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wFxRate] [numeric] (12, 6) NOT NULL CONSTRAINT [DF__mAgentIOU__wFxRa__29D8AC17] DEFAULT ((1)),
[wAmount] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__mAgentIOU__wAmou__2ACCD050] DEFAULT ((0)),
[wAmountHKD] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__mAgentIOU__wAmou__2BC0F489] DEFAULT ((0)),
[wTotSetAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__mAgentIOU__wTotS__2CB518C2] DEFAULT ((0)),
[wTotSetAmtHKD] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__mAgentIOU__wTotS__2DA93CFB] DEFAULT ((0)),
[wOutstanding] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__mAgentIOU__wOuts__2E9D6134] DEFAULT ((0)),
[wOutstandingHKD] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__mAgentIOU__wOuts__2F91856D] DEFAULT ((0)),
[wMType] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wTranType] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wOverdue] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgentIOU__wOver__3085A9A6] DEFAULT ('N'),
[wBadDebt] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgentIOU__wBadD__3179CDDF] DEFAULT ('N'),
[wRefRID] [bigint] NOT NULL,
[wLastSettleDt] [datetime2] NULL,
[wCreditDay] [int] NOT NULL CONSTRAINT [DF_mAgentIOU_wCreditDay] DEFAULT ((0)),
[wPenaltyRate] [numeric] (12, 6) NOT NULL CONSTRAINT [DF__mAgentIOU__wPena__33621651] DEFAULT ((0)),
[wFreezeAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__mAgentIOU__wFree__1D3DCB08] DEFAULT ((0)),
[wFreezeAmtHKD] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__mAgentIOU__wFree__6B3C5B20] DEFAULT ((0)),
[wRollSource] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentIOU_wRollSource] DEFAULT (''),
[wRateType] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentIOU_wRateType] DEFAULT ('D'),
[wMaxIOUHoldAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_mAgentIOU_wMaxIOUHoldAmt] DEFAULT ((0)),
[wSourceCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF_mAgentIOU_wSourceCurrCode] DEFAULT ('HKD'),
[wSourceFxRate] [numeric] (12, 6) NULL CONSTRAINT [DF_mAgentIOU_wSourceFxRate] DEFAULT ((1))
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[mAgentIOU] ADD CONSTRAINT [PK__mAgentIO__CA826B38526D75D2] PRIMARY KEY CLUSTERED  ([wAgentCodeIn], [wRefNo]) ON [PRIMARY]
GO

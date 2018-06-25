CREATE TABLE [dbo].[mForeignGameSiteDtl]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wForeignGameSiteRID] [bigint] NOT NULL,
[wType] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wValueFrom] [numeric] (18, 4) NULL CONSTRAINT [DF__mForeignG__wValu__3303BA4C] DEFAULT ((0)),
[wValueTo] [numeric] (18, 4) NULL CONSTRAINT [DF__mForeignG__wValu__33F7DE85] DEFAULT ((0)),
[wCommRate_Cash] [numeric] (18, 4) NULL CONSTRAINT [DF__mForeignG__wComm__34EC02BE] DEFAULT ((0)),
[wDrinkRate_Cash] [numeric] (18, 4) NULL CONSTRAINT [DF__mForeignG__wDrin__37C86F69] DEFAULT ((0)),
[wCommRate_IOU] [numeric] (18, 4) NULL CONSTRAINT [DF__mForeignG__wComm__36D44B30] DEFAULT ((0)),
[wDrinkRate_IOU] [numeric] (18, 4) NULL CONSTRAINT [DF__mForeignG__wDrin__35E026F7] DEFAULT ((0)),
[wExtraCommRate] [numeric] (18, 4) NULL CONSTRAINT [DF__mForeignG__wExtr__39B0B7DB] DEFAULT ((0)),
[wExtraCond_RollTimesCheckIn] [numeric] (18, 4) NULL CONSTRAINT [DF__mForeignG__wExtr__38BC93A2] DEFAULT ((0)),
[wTotalLossFrom] [numeric] (18, 4) NULL CONSTRAINT [DF__mForeignG__wTota__3B99004D] DEFAULT ((0)),
[wTotalLossTo] [numeric] (18, 4) NULL CONSTRAINT [DF__mForeignG__wTota__3D8148BF] DEFAULT ((0)),
[wDiscountRebateRate] [numeric] (18, 4) NULL CONSTRAINT [DF__mForeignG__wDisc__3E756CF8] DEFAULT ((0)),
[wExtraDiscountRebateRate] [numeric] (18, 4) NULL CONSTRAINT [DF__mForeignG__wExtr__405DB56A] DEFAULT ((0)),
[wExtraCond_CreditDay] [int] NULL CONSTRAINT [DF__mForeignG__wExtr__4245FDDC] DEFAULT ((0)),
[wExtraCond_TotalLossFrom] [numeric] (18, 4) NULL CONSTRAINT [DF__mForeignG__wExtr__4151D9A3] DEFAULT ((0)),
[wExtraCond_TotalLossTo] [numeric] (18, 4) NULL CONSTRAINT [DF__mForeignG__wExtr__3F699131] DEFAULT ((0)),
[wRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCreateDateTime] [datetime2] NULL,
[wTerminatedDateTime] [datetime2] NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__mForeignG__wUpdD__110B679F] DEFAULT ([dbo].[fnUTC8Now]()),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCapitalFxRate] [numeric] (12, 6) NOT NULL CONSTRAINT [DF__mForeignG__wCapi__3C8D2486] DEFAULT ((1)),
[wCapitalFxRateDiv] [numeric] (12, 6) NOT NULL CONSTRAINT [DF__mForeignG__wCapi__3AA4DC14] DEFAULT ((1))
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[mForeignGameSiteDtl] ADD CONSTRAINT [PK_mForeignGameSiteDtl] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO

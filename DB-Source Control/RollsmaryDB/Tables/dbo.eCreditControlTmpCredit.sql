CREATE TABLE [dbo].[eCreditControlTmpCredit]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF__eCreditCo__wCurD__7FEE2A9A] DEFAULT ([dbo].[fnUTC8Now]()),
[wDate] [date] NOT NULL,
[wShift] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wPeriodCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wNoticeDate] [date] NULL,
[wCreditTmpAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eCreditCo__wCred__00E24ED3] DEFAULT ((0)),
[wCreditLimitDate] [date] NULL,
[wCreditMarker] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eCreditCo__wCred__01D6730C] DEFAULT ((0)),
[wRemark] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eCreditCo__wRema__02CA9745] DEFAULT (''),
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__eCreditCo__wUpdD__03BEBB7E] DEFAULT ([dbo].[fnUTC8Now]())
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[eCreditControlTmpCredit] ADD CONSTRAINT [PK__eCreditC__FFEE74514464DB31] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO

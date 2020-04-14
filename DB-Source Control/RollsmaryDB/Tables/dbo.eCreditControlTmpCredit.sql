CREATE TABLE [dbo].[eCreditControlTmpCredit]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF__eCreditCo__wCurD__72A93E15] DEFAULT ([dbo].[fnUTC8Now]()),
[wDate] [date] NOT NULL,
[wShift] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wPeriodCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wNoticeDate] [date] NULL,
[wCreditTmpAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eCreditCo__wCred__739D624E] DEFAULT ((0)),
[wCreditMarker] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eCreditCo__wCred__74918687] DEFAULT ((0)),
[wRemark] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eCreditCo__wRema__7585AAC0] DEFAULT (''),
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__eCreditCo__wUpdD__7679CEF9] DEFAULT ([dbo].[fnUTC8Now]()),
[wCreditLimitDate] [date] NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eCreditControlTmpCredit] ADD CONSTRAINT [PK__eCreditC__FFEE74515A1EF24B] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

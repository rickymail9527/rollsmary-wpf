CREATE TABLE [dbo].[eCreditControlNotice]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF__eCreditCo__wCurD__71A00B43] DEFAULT ([dbo].[fnUTC8Now]()),
[wDate] [date] NOT NULL,
[wShift] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wPeriodCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wTitle] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eCreditCo__wTitl__72942F7C] DEFAULT (''),
[wTelNo] [varchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCreditAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eCreditCo__wCred__738853B5] DEFAULT ((0)),
[wCreditDate] [date] NOT NULL,
[wIOUOutstanding] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eCreditCo__wIOUO__747C77EE] DEFAULT ((0)),
[wIOUOutstandingExpire] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eCreditCo__wIOUO__75709C27] DEFAULT ((0)),
[wLastExpireDay] [int] NOT NULL CONSTRAINT [DF__eCreditCo__wLast__7664C060] DEFAULT ((0)),
[wPenalty] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eCreditCo__wPena__7758E499] DEFAULT ((0)),
[wResponse] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eCreditCo__wResp__784D08D2] DEFAULT (''),
[wSolution] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eCreditCo__wSolu__79412D0B] DEFAULT (''),
[wCenterRemark] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eCreditCo__wCent__7A355144] DEFAULT (''),
[wCEORemark] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eCreditCo__wCEOR__7B29757D] DEFAULT (''),
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__eCreditCo__wUpdD__7C1D99B6] DEFAULT ([dbo].[fnUTC8Now]()),
[wLastReturnDate] [date] NOT NULL CONSTRAINT [DF_eCreditControlNotice_wLastReturnDate] DEFAULT ('1900-01-01'),
[wLastReturnAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eCreditControlNotice_wLastReturnAmt] DEFAULT ((0)),
[wNotice] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eCreditControlNotice_wNotice] DEFAULT ('')
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
ALTER TABLE [dbo].[eCreditControlNotice] ADD CONSTRAINT [PK__eCreditC__FFEE745190DA4E79] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO

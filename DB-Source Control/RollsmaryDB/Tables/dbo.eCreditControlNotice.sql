CREATE TABLE [dbo].[eCreditControlNotice]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF__eCreditCo__wCurD__5AD1B484] DEFAULT ([dbo].[fnUTC8Now]()),
[wDate] [date] NOT NULL,
[wShift] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wPeriodCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wTitle] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eCreditCo__wTitl__5BC5D8BD] DEFAULT (''),
[wTelNo] [varchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCreditAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eCreditCo__wCred__5CB9FCF6] DEFAULT ((0)),
[wCreditDate] [date] NOT NULL,
[wIOUOutstanding] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eCreditCo__wIOUO__5DAE212F] DEFAULT ((0)),
[wIOUOutstandingExpire] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eCreditCo__wIOUO__5EA24568] DEFAULT ((0)),
[wLastExpireDay] [int] NOT NULL CONSTRAINT [DF__eCreditCo__wLast__5F9669A1] DEFAULT ((0)),
[wPenalty] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eCreditCo__wPena__608A8DDA] DEFAULT ((0)),
[wResponse] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eCreditCo__wResp__617EB213] DEFAULT (''),
[wSolution] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eCreditCo__wSolu__6272D64C] DEFAULT (''),
[wCenterRemark] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eCreditCo__wCent__6366FA85] DEFAULT (''),
[wCEORemark] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eCreditCo__wCEOR__645B1EBE] DEFAULT (''),
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__eCreditCo__wUpdD__654F42F7] DEFAULT ([dbo].[fnUTC8Now]()),
[wLastReturnDate] [date] NOT NULL CONSTRAINT [DF__eCreditCo__wLast__66436730] DEFAULT ('1900-01-01'),
[wLastReturnAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eCreditCo__wLast__67378B69] DEFAULT ((0)),
[wNotice] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eCreditCo__wNoti__682BAFA2] DEFAULT ('')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eCreditControlNotice] ADD CONSTRAINT [PK__eCreditC__FFEE745124C17661] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

CREATE TABLE [dbo].[eCreditControlNotice]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurDateTime] [datetime2] NOT NULL DEFAULT ([dbo].[fnUTC8Now]()),
[wDate] [date] NOT NULL,
[wShift] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wPeriodCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wTitle] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL DEFAULT (''),
[wTelNo] [varchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NULL,
[wCreditAmt] [numeric] (18, 4) NOT NULL DEFAULT ((0)),
[wCreditDate] [date] NOT NULL,
[wIOUOutstanding] [numeric] (18, 4) NOT NULL DEFAULT ((0)),
[wIOUOutstandingExpire] [numeric] (18, 4) NOT NULL DEFAULT ((0)),
[wLastExpireDay] [int] NOT NULL DEFAULT ((0)),
[wPenalty] [numeric] (18, 4) NOT NULL DEFAULT ((0)),
[wResponse] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL DEFAULT (''),
[wSolution] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL DEFAULT (''),
[wCenterRemark] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL DEFAULT (''),
[wCEORemark] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL DEFAULT (''),
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL DEFAULT ([dbo].[fnUTC8Now]()),
[wLastReturnDate] [date] NOT NULL CONSTRAINT [DF_eCreditControlNotice_wLastReturnDate] DEFAULT ('1900-01-01'),
[wLastReturnAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eCreditControlNotice_wLastReturnAmt] DEFAULT ((0)),
[wNotice] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eCreditControlNotice_wNotice] DEFAULT ('')
)
GO
ALTER TABLE [dbo].[eCreditControlNotice] ADD PRIMARY KEY CLUSTERED ([RowID])
GO

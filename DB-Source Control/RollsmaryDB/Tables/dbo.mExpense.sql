CREATE TABLE [dbo].[mExpense]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wExpTypeCode] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wExpTargetCode] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wExpCode] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wExpSubCode1] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wExpParentCode] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCName] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wEName] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wPrice] [numeric] (18, 4) NULL CONSTRAINT [DF__mExpense__wPrice__055B547F] DEFAULT ((0)),
[wDeductType] [char] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wTerminateDate] [date] NULL,
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__mExpense__wUpdDt__064F78B8] DEFAULT ([dbo].[fnUTC8Now]()),
[wSortNo] [int] NULL,
[wPrtGrp] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wLevel] [int] NULL,
[wType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wFxRate] [numeric] (12, 6) NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mExpense] ADD CONSTRAINT [PK__mExpense__5AEE82B9] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PK_mExpense03] ON [dbo].[mExpense] ([wCompNo], [wExpCode], [wType]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_eExpTran05_EP] ON [dbo].[mExpense] ([wType]) INCLUDE ([wCName], [wCompNo], [wExpTypeCode]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [NonClusteredIndex-20140730-082604] ON [dbo].[mExpense] ([wType], [wCompNo], [wExpCode]) ON [OLTP_DFG]
GO

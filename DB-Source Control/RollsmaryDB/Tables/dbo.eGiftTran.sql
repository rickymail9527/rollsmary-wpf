CREATE TABLE [dbo].[eGiftTran]
(
[RowID] [bigint] NOT NULL,
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF__eGiftTran__wCurD__5736F921] DEFAULT ([dbo].[fnUTC8Now]()),
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wEventDtlRid] [bigint] NOT NULL,
[wGiftType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wGotValue] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eGiftTran__wGotV__582B1D5A] DEFAULT ((0)),
[wUsedValue] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eGiftTran__wUsed__591F4193] DEFAULT ((0)),
[wGiftRid] [bigint] NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eGiftTran__wStat__5A1365CC] DEFAULT ('O'),
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__eGiftTran__wUpdD__5B078A05] DEFAULT ([dbo].[fnUTC8Now]()),
[wLastUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__eGiftTran__wLast__5BFBAE3E] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eGiftTran] ADD CONSTRAINT [PK__eGiftTra__FFEE7451EB55E780] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

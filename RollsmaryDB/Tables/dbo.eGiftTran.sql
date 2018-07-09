CREATE TABLE [dbo].[eGiftTran]
(
[RowID] [bigint] NOT NULL,
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF__eGiftTran__wCurD__1D402D0D] DEFAULT ([dbo].[fnUTC8Now]()),
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wEventDtlRid] [bigint] NOT NULL,
[wGiftType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wGotValue] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eGiftTran__wGotV__1E345146] DEFAULT ((0)),
[wUsedValue] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eGiftTran__wUsed__1F28757F] DEFAULT ((0)),
[wGiftRid] [bigint] NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eGiftTran__wStat__201C99B8] DEFAULT ('O'),
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__eGiftTran__wUpdD__2110BDF1] DEFAULT ([dbo].[fnUTC8Now]()),
[wLastUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__eGiftTran__wLast__2204E22A] DEFAULT ([dbo].[fnUTC8Now]())
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[eGiftTran] ADD CONSTRAINT [PK__eGiftTra__FFEE745154E2139C] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
EXEC sp_addextendedproperty N'MS_Description', N'POINTS | ITEM | CASH', 'SCHEMA', N'dbo', 'TABLE', N'eGiftTran', 'COLUMN', N'wGiftType'
GO

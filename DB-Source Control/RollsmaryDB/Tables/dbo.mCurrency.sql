CREATE TABLE [dbo].[mCurrency]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mCurrency__wCurr__49C3F6B7] DEFAULT (''),
[wCName] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mCurrency__wCNam__5C6E4D85] DEFAULT (''),
[wEName] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mCurrency__wENam__5D6271BE] DEFAULT (''),
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__mCurrency__wUpdD__5E5695F7] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mCurrency] ADD CONSTRAINT [PK__mCurrency__46E78A0C] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

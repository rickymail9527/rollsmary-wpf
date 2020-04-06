CREATE TABLE [dbo].[mCurrency]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mCurrency__wCurr__49C3F6B7] DEFAULT (''),
[wCName] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mCurrency__wCNam__4AB81AF0] DEFAULT (''),
[wEName] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mCurrency__wENam__4BAC3F29] DEFAULT (''),
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__mCurrency__wUpdD__615C547D] DEFAULT ([dbo].[fnUTC8Now]())
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[mCurrency] ADD CONSTRAINT [PK__mCurrency__46E78A0C] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO

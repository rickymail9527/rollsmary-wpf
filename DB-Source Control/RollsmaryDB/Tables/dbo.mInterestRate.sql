CREATE TABLE [dbo].[mInterestRate]
(
[RowId] [bigint] NOT NULL IDENTITY(1, 1),
[wYear] [varchar] (4) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wMonth] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wInterestRate] [numeric] (18, 4) NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__mInterest__wUpdD__1E6562BD] DEFAULT ([dbo].[fnUTC8Now]()),
[wCanModify] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mInterestRate_wCanModify] DEFAULT ('Y'),
[wLastCalcDt] [datetime2] NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wLocation] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wUserLineGrp] [nvarchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wLocationGrp] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[mInterestRate] ADD CONSTRAINT [PK_mInterestRate] PRIMARY KEY CLUSTERED  ([RowId]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [PI_mInterestRate01] ON [dbo].[mInterestRate] ([wYear], [wMonth]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO

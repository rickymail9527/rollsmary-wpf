CREATE TABLE [dbo].[mInterestRate]
(
[RowId] [bigint] NOT NULL IDENTITY(1, 1),
[wYear] [varchar] (4) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wMonth] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wInterestRate] [numeric] (18, 4) NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__mInterest__wUpdD__7485CE38] DEFAULT ([dbo].[fnUTC8Now]()),
[wCanModify] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mInterest__wCanM__7579F271] DEFAULT ('Y'),
[wLastCalcDt] [datetime2] NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wLocation] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wUserLineGrp] [nvarchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wLocationGrp] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mInterestRate] ADD CONSTRAINT [PK_mInterestRate] PRIMARY KEY CLUSTERED  ([RowId]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_mInterestRate01] ON [dbo].[mInterestRate] ([wYear], [wMonth]) ON [OLTP_DFG]
GO

CREATE TABLE [dbo].[eChipIntTmp]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wYear] [varchar] (4) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wMonth] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wUpdateDate] [datetime2] NOT NULL CONSTRAINT [DF__eChipIntT__wUpda__34F3C25A] DEFAULT ([dbo].[fnUTC8Now]()),
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wInterest] [numeric] (18, 4) NOT NULL,
[wNormInterst] [numeric] (18, 4) NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wFxRate] [numeric] (12, 6) NULL,
[wUserLineGrp] [nvarchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF_eChipIntTmp_wUserLineGrp] DEFAULT (''),
[wIsDividend] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wLocationGrp] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wBatch] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [PRIMARY]
WITH
(
DATA_COMPRESSION = PAGE
)
GO
ALTER TABLE [dbo].[eChipIntTmp] ADD CONSTRAINT [PK__eChipIntTmp] PRIMARY KEY CLUSTERED  ([RowID]) WITH (DATA_COMPRESSION = PAGE) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [PI_eChipIntTmp01] ON [dbo].[eChipIntTmp] ([wYear], [wMonth]) WITH (FILLFACTOR=100, DATA_COMPRESSION = PAGE) ON [OLTP_IFG]
GO

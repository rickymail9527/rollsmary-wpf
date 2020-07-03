CREATE TABLE [dbo].[eMthEndFxRate]
(
[RowID] [bigint] NOT NULL,
[wYearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wToCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wFxRate] [numeric] (12, 6) NOT NULL,
[wFxRateDivide] [numeric] (12, 6) NOT NULL,
[wFxRateDaily] [numeric] (12, 6) NOT NULL,
[wFxRateDivideDaily] [numeric] (12, 6) NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wLocationGrp] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wLineGrp] [nvarchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eMthEndFxRate_wType] DEFAULT ('')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eMthEndFxRate] ADD CONSTRAINT [PK_eMthEndFxRate] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [eMthEndFxRate_idx2] ON [dbo].[eMthEndFxRate] ([wYearMth], [wCurrCode], [wToCurrCode], [wLineGrp]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO

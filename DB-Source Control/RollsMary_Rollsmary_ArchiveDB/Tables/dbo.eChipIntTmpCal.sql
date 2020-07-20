CREATE TABLE [dbo].[eChipIntTmpCal]
(
[RowID] [bigint] NOT NULL,
[wYear] [varchar] (4) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wMonth] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wUpdateDate] [datetime2] NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wOrgInterest] [numeric] (18, 4) NOT NULL,
[wOrgNormInterest] [numeric] (18, 4) NOT NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wFxRate] [numeric] (12, 6) NOT NULL,
[wUserLineGrp] [nvarchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wIsDividend] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wLocationGrp] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wBatch] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wHandlingFee] [numeric] (18, 4) NOT NULL,
[wRecalInterest] [numeric] (18, 4) NOT NULL,
[wRealInterest] [numeric] (18, 4) NOT NULL,
[wRecalNormInterest] [numeric] (18, 4) NOT NULL,
[wRealNormInterest] [numeric] (18, 4) NOT NULL
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[eChipIntTmpCal] ADD CONSTRAINT [PK_eChipIntTmpCal] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO

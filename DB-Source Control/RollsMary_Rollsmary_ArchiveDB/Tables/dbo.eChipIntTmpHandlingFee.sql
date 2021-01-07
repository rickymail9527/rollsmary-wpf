CREATE TABLE [dbo].[eChipIntTmpHandlingFee]
(
[RowID] [bigint] NOT NULL,
[wYear] [varchar] (4) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wMonth] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wFreeHandlingFee] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRollingHKD] [numeric] (22, 4) NOT NULL,
[wReturnMHKD] [numeric] (18, 4) NOT NULL,
[wFreezeMHKD] [numeric] (18, 6) NOT NULL,
[wOffsetAmtHKD] [numeric] (22, 6) NOT NULL,
[wCashChipHandlingFee] [numeric] (18, 4) NOT NULL,
[wOffsetHandlingFee] [numeric] (18, 4) NOT NULL,
[wRecalHandlingFee] [numeric] (18, 4) NOT NULL,
[wRealHandlingFee] [numeric] (18, 4) NOT NULL
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[eChipIntTmpHandlingFee] ADD CONSTRAINT [PK_eChipIntTmpHandlingFee] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO

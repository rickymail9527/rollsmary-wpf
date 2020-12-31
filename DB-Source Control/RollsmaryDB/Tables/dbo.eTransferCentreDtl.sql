CREATE TABLE [dbo].[eTransferCentreDtl]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wGuid] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCompNo] [int] NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurDateTime] [datetime2] NOT NULL,
[wShiftDate] [date] NOT NULL,
[wShift] [int] NOT NULL,
[wPeriodCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wProcessType] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSubType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRelatType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRelatSubType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wFmCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wFmAmount] [numeric] (18, 4) NOT NULL,
[wFxRate] [numeric] (12, 6) NOT NULL,
[wToCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wToAmount] [numeric] (18, 4) NOT NULL,
[wFxRateToHKD] [numeric] (12, 6) NOT NULL,
[wAmountHKD] [numeric] (18, 4) NOT NULL,
[wFreeHandlingFee] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wIsTransfer] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCustomerRid] [bigint] NOT NULL CONSTRAINT [DF_eTransferCentreDtl_wCustRid] DEFAULT ((0))
)
GO
ALTER TABLE [dbo].[eTransferCentreDtl] ADD CONSTRAINT [PK_eTransferCentreDtl_1] PRIMARY KEY CLUSTERED  ([RowID])
GO
CREATE NONCLUSTERED INDEX [PI_eTransferCentreDtl_01] ON [dbo].[eTransferCentreDtl] ([wGuid], [wCurDateTime], [wAgentCodeIn], [wProcessType], [wType], [wSubType], [wRelatType], [wRelatSubType], [wFreeHandlingFee])
GO

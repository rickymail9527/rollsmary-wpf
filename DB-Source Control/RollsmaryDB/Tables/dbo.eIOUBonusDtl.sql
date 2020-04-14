CREATE TABLE [dbo].[eIOUBonusDtl]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wCompNo] [int] NOT NULL,
[wRollTranNo] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wYearMth_Create] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAgentCodeIn_Gain] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRolling] [numeric] (18, 6) NULL,
[wComm_Cash] [numeric] (18, 6) NULL,
[wComm_IOU] [numeric] (18, 6) NULL,
[wComm_Share] [numeric] (18, 6) NULL,
[wComm_CIOU] [numeric] (18, 6) NULL,
[wPartialPercentage] [numeric] (5, 2) NULL,
[wCommGain_Cash] [numeric] (18, 6) NULL,
[wCommGain_IOU] [numeric] (18, 6) NULL,
[wCommGain_Share] [numeric] (18, 6) NULL,
[wCommGain_CIOU] [numeric] (18, 6) NULL,
[wYearMth_Complete] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSettleTranNo] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wStatus] [varchar] (8) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__eIOUBonus__wUpdD__1A21673B] DEFAULT ([dbo].[fnUTC8Now]()),
[wRollTypeCode] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wFxRate] [numeric] (12, 6) NULL,
[wFxRateCurrToLocal] [numeric] (12, 6) NULL,
[wFxRateDivideCurrToLocal] [numeric] (12, 6) NULL,
[wRollingOrg] [numeric] (18, 4) NULL,
[wComm_MIOU] [numeric] (18, 6) NULL,
[wCommGain_MIOU] [numeric] (18, 6) NULL
) ON [OLTP_DFG]
WITH
(
DATA_COMPRESSION = PAGE
)
GO
ALTER TABLE [dbo].[eIOUBonusDtl] ADD CONSTRAINT [PK__eIOUBonu__FFEE7451458BB384] PRIMARY KEY CLUSTERED  ([RowID]) WITH (DATA_COMPRESSION = PAGE) ON [OLTP_DFG]
GO

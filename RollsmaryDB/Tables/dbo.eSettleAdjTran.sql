CREATE TABLE [dbo].[eSettleAdjTran]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL CONSTRAINT [DF__eSettleAd__wComp__5C6CB6D7] DEFAULT ((0)),
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eSettleAd__wCage__5D60DB10] DEFAULT (''),
[wTranNo] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eSettleAd__wTran__5E54FF49] DEFAULT (''),
[wPeriodCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wToCompNo] [int] NOT NULL CONSTRAINT [DF__eSettleAd__wToCo__603D47BB] DEFAULT ((0)),
[wItemCode] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eSettleAd__wItem__61316BF4] DEFAULT (''),
[wFrAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eSettleAd__wFrAg__6225902D] DEFAULT (''),
[wToAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eSettleAd__wToAg__6319B466] DEFAULT (''),
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eSettleAd__wCurr__640DD89F] DEFAULT (''),
[wAmount] [numeric] (18, 4) NOT NULL,
[wSettleTranNo] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eSettleAd__wSett__65F62111] DEFAULT (''),
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__eSettleAd__wUpdD__06F7ED80] DEFAULT ([dbo].[fnUTC8Now]())
) ON [PRIMARY]
WITH
(
DATA_COMPRESSION = PAGE
)
GO
ALTER TABLE [dbo].[eSettleAdjTran] ADD CONSTRAINT [PK__eSettleAdjTran__5B78929E] PRIMARY KEY CLUSTERED  ([RowID]) WITH (DATA_COMPRESSION = PAGE) ON [PRIMARY]
GO

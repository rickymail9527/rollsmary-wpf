CREATE TABLE [dbo].[eIOUBonus]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wRollTranNo] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wDiffAmt] [numeric] (18, 6) NULL CONSTRAINT [DF__eIOUBonus__wDiff__1C09AFAD] DEFAULT ((0)),
[wHoldAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wHoldDatetime] [datetime2] NULL,
[wCompleteDatetime] [datetime2] NULL,
[wCompleteYear] [varchar] (4) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCompleteMonth] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eIOUBonus__wStat__1CFDD3E6] DEFAULT ('A'),
[wPartialPercentage] [numeric] (5, 2) NULL CONSTRAINT [DF__eIOUBonus__wPart__1DF1F81F] DEFAULT ((0)),
[wShareRolling] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eIOUBonus__wShar__0CFADF99] DEFAULT ((0)),
[wIOURolling] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eIOUBonus__wIOUR__0DEF03D2] DEFAULT ((0)),
[wCIOURolling] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eIOUBonus__wCIOU__0EE3280B] DEFAULT ((0)),
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__eIOUBonus__wUpdD__21C28903] DEFAULT ([dbo].[fnUTC8Now]()),
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wFxRate] [numeric] (12, 6) NULL,
[wMIOURolling] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eIOUBonus__wMIOU__338DCA31] DEFAULT ((0))
) ON [OLTP_DFG]
WITH
(
DATA_COMPRESSION = PAGE
)
GO
ALTER TABLE [dbo].[eIOUBonus] ADD CONSTRAINT [PK__eIOUBonu__FFEE7451F583ABEF] PRIMARY KEY CLUSTERED  ([RowID]) WITH (DATA_COMPRESSION = PAGE) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_eIOUBonus01] ON [dbo].[eIOUBonus] ([wRollTranNo]) WITH (FILLFACTOR=100, DATA_COMPRESSION = PAGE) ON [OLTP_IFG]
GO

CREATE TABLE [dbo].[eIOUPenaltyDtl]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wPenaltyRID] [bigint] NULL,
[wYearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wDate] [date] NULL,
[wIOURid] [bigint] NULL,
[wBFRemain] [numeric] (18, 4) NULL,
[wRtnAmt] [numeric] (18, 4) NULL,
[wRtnDate] [date] NULL,
[wPenaltyDays] [int] NULL,
[wPenaltyRate] [numeric] (18, 4) NULL,
[wCurPenalty] [numeric] (18, 4) NULL,
[wRemainAmt] [numeric] (18, 4) NULL,
[wStatus] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__eIOUPenal__wUpdD__668B1DEE] DEFAULT ([dbo].[fnUTC8Now]()),
[wType] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wMType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wFxRate] [numeric] (12, 6) NULL,
[wBFRemainHKD] [numeric] (18, 4) NULL,
[wRtnAmtHKD] [numeric] (18, 4) NULL,
[wCurPenaltyHKD] [numeric] (18, 4) NULL,
[wRemainAmtHKD] [numeric] (18, 4) NULL,
[wCurPenaltyRtn] [numeric] (18, 4) NULL
) ON [PRIMARY]
WITH
(
DATA_COMPRESSION = PAGE
)
GO
ALTER TABLE [dbo].[eIOUPenaltyDtl] ADD CONSTRAINT [PK_eIOUPenaltyDtl] PRIMARY KEY CLUSTERED  ([RowID]) WITH (DATA_COMPRESSION = PAGE) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [PI_eIOUPenaltyDtl02] ON [dbo].[eIOUPenaltyDtl] ([wPenaltyRID], [wStatus], [wType]) WITH (FILLFACTOR=100, DATA_COMPRESSION = PAGE) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eIOUPenaltyDtl03] ON [dbo].[eIOUPenaltyDtl] ([wStatus], [wType]) INCLUDE ([wCurPenaltyHKD], [wIOURid], [wPenaltyRID], [wYearMth]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eIOUPenaltyDtl01] ON [dbo].[eIOUPenaltyDtl] ([wStatus], [wType], [wMType], [wYearMth]) INCLUDE ([wBFRemain], [wCurPenalty], [wPenaltyDays], [wPenaltyRate], [wPenaltyRID], [wRemainAmt], [wRtnAmt], [wRtnDate]) WITH (FILLFACTOR=100, DATA_COMPRESSION = PAGE) ON [OLTP_IFG]
GO

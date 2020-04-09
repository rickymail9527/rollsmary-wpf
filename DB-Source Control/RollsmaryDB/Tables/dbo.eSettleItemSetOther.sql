CREATE TABLE [dbo].[eSettleItemSetOther]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wCompNo] [int] NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wYearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSetCode] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wValue] [numeric] (18, 4) NULL,
[wRemark] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__eSettleIt__wUpdD__7FF780E4] DEFAULT ([dbo].[fnUTC8Now]()),
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wFxRate] [numeric] (12, 6) NULL
) ON [OLTP_DFG]
WITH
(
DATA_COMPRESSION = PAGE
)
GO
ALTER TABLE [dbo].[eSettleItemSetOther] ADD CONSTRAINT [PK_eSettleItemSetOther] PRIMARY KEY CLUSTERED  ([RowID]) WITH (DATA_COMPRESSION = PAGE) ON [OLTP_DFG]
GO

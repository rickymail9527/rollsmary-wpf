CREATE TABLE [dbo].[eTableTran]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL,
[wTableCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurDateTime] [datetime2] NULL DEFAULT ([dbo].[fnUTC8Now]()),
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCustName] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NOT NULL,
[wBookDateTime] [datetime2] NULL,
[wBookDateTimeTo] [datetime2] NULL,
[wInDateTime] [datetime2] NOT NULL,
[wOutDateTime] [datetime2] NULL,
[wCapital] [numeric] (18, 4) NULL,
[wRemark] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL DEFAULT ([dbo].[fnUTC8Now]()),
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wFxRate] [numeric] (12, 6) NULL
)
GO
ALTER TABLE [dbo].[eTableTran] ADD CONSTRAINT [PK_eTableTran] PRIMARY KEY CLUSTERED ([RowID])
GO
CREATE NONCLUSTERED INDEX [PI_eTableTran01] ON [dbo].[eTableTran] ([wUpdDt])
GO

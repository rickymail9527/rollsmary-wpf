CREATE TABLE [dbo].[eAgentCardCreditTran]
(
[RowID] [bigint] NOT NULL,
[wCardCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wYear] [varchar] (4) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wMonth] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCreditAmt] [numeric] (18, 4) NULL CONSTRAINT [DF__eAgentCar__wCred__4A8F946C] DEFAULT ((0)),
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__eAgentCar__wUpdD__4B83B8A5] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
WITH
(
DATA_COMPRESSION = PAGE
)
GO
ALTER TABLE [dbo].[eAgentCardCreditTran] ADD CONSTRAINT [PK__eAgentCardCreditTran] PRIMARY KEY CLUSTERED  ([RowID]) WITH (DATA_COMPRESSION = PAGE) ON [OLTP_DFG]
GO

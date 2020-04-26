CREATE TABLE [dbo].[eAgentCardCashTran]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCardCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurDateTime] [datetime2] NOT NULL,
[wCashInAmt] [numeric] (18, 6) NOT NULL CONSTRAINT [DF__eAgentCar__wCash__44A1B0EC] DEFAULT ((0)),
[wBal] [numeric] (18, 6) NOT NULL CONSTRAINT [DF__eAgentCard__wBal__4595D525] DEFAULT ((0)),
[wRemark] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wTxNo] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wUpdBy] [bigint] NOT NULL CONSTRAINT [DF__eAgentCar__wUpdB__4689F95E] DEFAULT ((0)),
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__eAgentCar__wUpdD__477E1D97] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
WITH
(
DATA_COMPRESSION = PAGE
)
GO
ALTER TABLE [dbo].[eAgentCardCashTran] ADD CONSTRAINT [PK__eAgentCa__FFEE7451DDA8368D] PRIMARY KEY CLUSTERED  ([RowID]) WITH (DATA_COMPRESSION = PAGE) ON [OLTP_DFG]
GO

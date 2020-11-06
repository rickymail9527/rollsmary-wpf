CREATE TABLE [dbo].[eTableTranDtl]
(
[RowID] [bigint] NOT NULL,
[wTableTranRID] [bigint] NULL,
[wProcessDateTime] [datetime2] NULL,
[wTranType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wMoneyType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAmount] [numeric] (18, 4) NULL,
[wChgTableTotal] [numeric] (18, 4) NULL,
[wChgTableTo] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRemark] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__eTableTra__wUpdD__04F1402B] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eTableTranDtl] ADD CONSTRAINT [PK_eTableTranDtl] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

CREATE TABLE [dbo].[eOpenTranRequestDtl]
(
[RowID] [bigint] NOT NULL,
[wRequestRid] [bigint] NOT NULL,
[wToAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAction] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAmount] [numeric] (18, 4) NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eOpenTranRequestDtl] ADD CONSTRAINT [PK_eOpenTranRequestDtl] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

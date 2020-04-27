CREATE TABLE [dbo].[eAgentAccountTypeTran]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wBatchNo] [int] NOT NULL,
[wDate] [date] NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAccountTypeFm] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAccountTypeFmNum] [int] NULL,
[wAccountTypeTo] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAccountTypeToNum] [int] NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__eAgentAcc__wUpdD__033E01E3] DEFAULT ([dbo].[fnUTC8Now]()),
[wValidDate] [date] NULL,
[wRolling] [numeric] (22, 4) NULL CONSTRAINT [DF__eAgentAcc__wRoll__0432261C] DEFAULT ((0)),
[wCompNo] [int] NULL
) ON [OLTP_DFG]
WITH
(
DATA_COMPRESSION = PAGE
)
GO
ALTER TABLE [dbo].[eAgentAccountTypeTran] ADD CONSTRAINT [PK__eAgentAccountTypeTran] PRIMARY KEY CLUSTERED  ([RowID]) WITH (DATA_COMPRESSION = PAGE) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI__eAgentAccountTypeTran03] ON [dbo].[eAgentAccountTypeTran] ([wBatchNo], [wAgentCodeIn]) WITH (FILLFACTOR=100, DATA_COMPRESSION = PAGE) ON [OLTP_IFG]
GO

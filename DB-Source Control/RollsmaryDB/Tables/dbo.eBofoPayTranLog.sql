CREATE TABLE [dbo].[eBofoPayTranLog]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wCurDateTime] [datetime2] NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wBofoPayTranNo] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAmount] [decimal] (18, 4) NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eBofoPayTranLog] ADD CONSTRAINT [PK_eBofoPayTranLog] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

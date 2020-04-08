CREATE TABLE [dbo].[TelebetTipsTransfer_Log]
(
[RowID] [bigint] NOT NULL,
[eChipTran_wGuid] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[action_PitYear] [varchar] (4) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[action_PitMonth] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[action_CurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[action_Ratio] [numeric] (18, 4) NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[TelebetTipsTransfer_Log] ADD CONSTRAINT [PK_telebetTipsTransfer_Log] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

CREATE TABLE [dbo].[eAgentCommissionCondition]
(
[RowID] [bigint] NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wPeriod] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCrtDt] [datetime] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime] NOT NULL,
[wUpdBy] [bigint] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eAgentCommissionCondition] ADD CONSTRAINT [PK_eAgentCommissionCondition] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [IX_eAgentCommissionCondition] ON [dbo].[eAgentCommissionCondition] ([RowID]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO

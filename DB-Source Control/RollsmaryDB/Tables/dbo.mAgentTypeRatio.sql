CREATE TABLE [dbo].[mAgentTypeRatio]
(
[RowID] [bigint] NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAgentCount] [int] NOT NULL,
[wGamblersCount] [int] NOT NULL,
[wAgentCapital] [numeric] (22, 4) NOT NULL,
[wGamblersCapital] [numeric] (22, 4) NOT NULL,
[wYearMonth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mAgentTypeRatio] ADD CONSTRAINT [PK_mAgentTypeRatio] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_mAgentTypeRatio01] ON [dbo].[mAgentTypeRatio] ([wAgentCodeIn], [wYearMonth]) INCLUDE ([RowID]) ON [OLTP_IFG]
GO

CREATE TABLE [dbo].[eSettleItemSetVersion]
(
[RowID] [bigint] NOT NULL,
[wCurDateTime] [datetime2] NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wYear] [varchar] (4) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wMonth] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wVersion] [int] NOT NULL,
[wEnableAppsSettle] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eSettleItemSetVersion] ADD CONSTRAINT [PK_eSettleItemSetVersion] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

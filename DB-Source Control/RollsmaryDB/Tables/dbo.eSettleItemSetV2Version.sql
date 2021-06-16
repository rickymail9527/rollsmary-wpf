CREATE TABLE [dbo].[eSettleItemSetV2Version]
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
)
GO
ALTER TABLE [dbo].[eSettleItemSetV2Version] ADD CONSTRAINT [PK_eSettleItemSetV2Version] PRIMARY KEY CLUSTERED  ([RowID])
GO

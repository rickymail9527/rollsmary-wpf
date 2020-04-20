CREATE TABLE [dbo].[mAccountingSettle]
(
[RowID] [bigint] NOT NULL,
[wType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCompNo] [int] NOT NULL,
[wEffectYearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wExpiryYearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wDesc] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wCrtDt] [datetime2] NOT NULL,
[wUpdby] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mAccountingSettle] ADD CONSTRAINT [PK_mAccountingSettle] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

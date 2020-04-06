CREATE TABLE [dbo].[PokerNews]
(
[RowID] [bigint] NOT NULL,
[PokerTranRID] [bigint] NOT NULL,
[EffectDT] [datetime2] NOT NULL,
[ExpireDT] [datetime2] NOT NULL,
[PrivacyView] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[PrivacyViewData] [nvarchar] (4000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[NewsDT] [datetime2] NOT NULL,
[IsPinTop] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[UpdBy] [bigint] NOT NULL,
[UpdDT] [datetime2] NOT NULL,
[CrtBy] [bigint] NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[PokerNews] ADD CONSTRAINT [PK_PokerNews] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

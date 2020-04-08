CREATE TABLE [dbo].[mAccountingMiscItem]
(
[RowID] [bigint] NOT NULL,
[wLocationGrp] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wItemCd] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wItemCName] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wGroup] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wIsEditable] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSeqNo] [int] NOT NULL,
[wEffectYearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wExpiryYearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAccountingMiscItem_wStatus] DEFAULT ('A'),
[wCrtBy] [bigint] NOT NULL,
[wCrtDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mAccountingMiscItem] ADD CONSTRAINT [PK_mAccountingMiscItem] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

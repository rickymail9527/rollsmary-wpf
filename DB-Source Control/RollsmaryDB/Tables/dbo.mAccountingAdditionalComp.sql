CREATE TABLE [dbo].[mAccountingAdditionalComp]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCompCName] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wLocationGrp] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSortSeq] [int] NOT NULL,
[wEffectYearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wExpiryYearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wGroup] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRollType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAccountingAdditionalComp_wRollType] DEFAULT (''),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAccountingAdditionalComp_wStatus] DEFAULT ('A'),
[wCrtBy] [bigint] NOT NULL,
[wCrtDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mAccountingAdditionalComp] ADD CONSTRAINT [PK_mAccountingAdditionalComp] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

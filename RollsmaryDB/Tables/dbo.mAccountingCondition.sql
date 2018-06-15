CREATE TABLE [dbo].[mAccountingCondition]
(
[RowID] [bigint] NOT NULL,
[wSeqNo] [int] NULL CONSTRAINT [DF_mAccountingCondition_wSeqNo] DEFAULT ((0)),
[wQueryType] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wQueryCase] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wQueryValue] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wQueryDataType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAccountingCondition_wQueryDataType] DEFAULT (''),
[wResultParamName] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wResultValue] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAccountingCondition_wResultValue] DEFAULT (''),
[wResultDataType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAccountingCondition_wResultDataType] DEFAULT (''),
[wEffectYearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAccountingCondition_wEffectYearMth] DEFAULT (''),
[wExpiryYearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAccountingCondition_wExpiryYearMth] DEFAULT (''),
[wDesc] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAccountingCondition_wDesc] DEFAULT (''),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAccountingCondition_wStatus] DEFAULT ('A'),
[wCrtBy] [bigint] NOT NULL,
[wCrtDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mAccountingCondition] ADD CONSTRAINT [PK_mAccountingCondition] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

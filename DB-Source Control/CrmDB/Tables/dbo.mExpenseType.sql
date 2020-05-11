CREATE TABLE [dbo].[mExpenseType]
(
[RowID] [bigint] NOT NULL,
[wCode] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wExpCat] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wGiftType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mExpenseType_wParentCode] DEFAULT (''),
[wGiftSubtype] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSeqNo] [int] NOT NULL CONSTRAINT [DF_mExpenseType_wSeqNo] DEFAULT ((0)),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mExpenseType_wStatus] DEFAULT ('A'),
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[mExpenseType] ADD CONSTRAINT [PK_mExpenseType] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO

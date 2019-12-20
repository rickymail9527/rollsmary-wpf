CREATE TABLE [dbo].[mProfileAgent_SettleInstant]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wRegionRID] [bigint] NULL,
[wRegionGrp] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCompNo] [int] NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wGradeType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wTreatmentGrade] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCommBase] [numeric] (18, 4) NULL,
[wPointBase] [numeric] (18, 4) NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mProfileAgent_SettleInstant_wStatus] DEFAULT ('A'),
[wCreateDt] [datetime2] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wTerminateDt] [datetime2] NULL,
[wUpdBy] [bigint] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mProfileAgent_SettleInstant] ADD CONSTRAINT [PK_mProfileAgent_SettleInstant] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

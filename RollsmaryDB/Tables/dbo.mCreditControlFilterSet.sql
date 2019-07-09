CREATE TABLE [dbo].[mCreditControlFilterSet]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wVersionNumber] [int] NOT NULL,
[wFilterType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wFilterGrp] [int] NOT NULL,
[wFilterSQLStr] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mCreditControlFilterSet_wOperator] DEFAULT (''),
[wDesc] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mCreditControlFilterSet_wDesc] DEFAULT (''),
[wDesc_Eng] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mCreditControlFilterSet_wDesc1] DEFAULT ('')
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
ALTER TABLE [dbo].[mCreditControlFilterSet] ADD CONSTRAINT [PK_mCreditControlFilterSet] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO

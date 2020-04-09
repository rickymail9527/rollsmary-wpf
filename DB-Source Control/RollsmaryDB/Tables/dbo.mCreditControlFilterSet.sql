CREATE TABLE [dbo].[mCreditControlFilterSet]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wVersionNumber] [int] NOT NULL,
[wFilterType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wFilterGrp] [int] NOT NULL,
[wFilterSQLStr] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mCreditCo__wFilt__45226A87] DEFAULT (''),
[wDesc] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mCreditCo__wDesc__46168EC0] DEFAULT (''),
[wDesc_Eng] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mCreditCo__wDesc__470AB2F9] DEFAULT ('')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mCreditControlFilterSet] ADD CONSTRAINT [PK_mCreditControlFilterSet] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

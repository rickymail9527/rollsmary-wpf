CREATE TABLE [dbo].[mParam_backup]
(
[RowID] [bigint] NOT NULL,
[wFunctionCd] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wParamName] [varchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mParam_backup_wParamName] DEFAULT (''),
[wLabelName] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wParamType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wDesc] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSourceType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSource] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wInputValidation] [varchar] (300) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wIsNull] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mParam_backup_wIsNull] DEFAULT ('Y'),
[wInternalRemark] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wHasAllOption] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSort] [int] NULL
)
GO
ALTER TABLE [dbo].[mParam_backup] ADD CONSTRAINT [PK_mParam_backup] PRIMARY KEY CLUSTERED ([RowID], [wFunctionCd])
GO

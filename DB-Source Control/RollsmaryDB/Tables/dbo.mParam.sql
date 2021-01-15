CREATE TABLE [dbo].[mParam]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wFunctionCd] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wParamName] [varchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mParam__wParamNa__4FABB149] DEFAULT (''),
[wLabelName] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wParamType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wDesc] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSourceType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSource] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wInputValidation] [varchar] (300) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wIsNull] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mParam__wIsNull__1B358705] DEFAULT ('Y'),
[wInternalRemark] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wHasAllOption] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mParam__wHasAllO__1C29AB3E] DEFAULT ('N'),
[wSort] [int] NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mParam] ADD CONSTRAINT [PK_mParam] PRIMARY KEY CLUSTERED  ([RowID], [wFunctionCd]) ON [OLTP_DFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'Regular Expression', 'SCHEMA', N'dbo', 'TABLE', N'mParam', 'COLUMN', N'wInputValidation'
GO
EXEC sp_addextendedproperty N'MS_Description', N'TEXT/COMBO/LIST/CHECK', 'SCHEMA', N'dbo', 'TABLE', N'mParam', 'COLUMN', N'wParamType'
GO

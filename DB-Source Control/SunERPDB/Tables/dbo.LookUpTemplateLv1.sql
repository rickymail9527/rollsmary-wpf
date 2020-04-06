CREATE TABLE [dbo].[LookUpTemplateLv1]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[ProcessType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[ProcessCode] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[TemplateValue] [nvarchar] (4000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[TemplateDesc] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[LookUpTemplateLv1] ADD CONSTRAINT [PK_LookUpTemplateLv1] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

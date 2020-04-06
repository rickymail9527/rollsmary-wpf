CREATE TABLE [dbo].[LookUpTemplateLv2]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[ProcessType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[ProcessCode] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[TemplateName] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[TemplateDesc] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[ParamRemark] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[LookUpTemplateLv2] ADD CONSTRAINT [PK_LookUpTemplateLv2] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

CREATE TABLE [dbo].[LabelDisplay]
(
[LabelCode] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[LabelType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[DeptCode] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[LineGrp] [nvarchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL
)
GO
ALTER TABLE [dbo].[LabelDisplay] ADD CONSTRAINT [PK_LabelDisplay] PRIMARY KEY CLUSTERED  ([LabelCode], [LabelType], [DeptCode])
GO
CREATE NONCLUSTERED INDEX [IX_LabelDisplay] ON [dbo].[LabelDisplay] ([LabelCode], [DeptCode])
GO

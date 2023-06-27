CREATE TABLE [dbo].[RebateApplication]
(
[RowID] [bigint] NOT NULL,
[JsonContent] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_RebateApplication_JsonContent] DEFAULT ('')
)
GO
ALTER TABLE [dbo].[RebateApplication] ADD CONSTRAINT [PK_RebateApplication] PRIMARY KEY CLUSTERED ([RowID])
GO

CREATE TABLE [dbo].[mSMSManageTel]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wGroup] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wTel] [varchar] (3000) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NULL,
[wOutput] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wLineGrp] [nvarchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
)
GO
ALTER TABLE [dbo].[mSMSManageTel] ADD CONSTRAINT [PK_mSMSManageTel] PRIMARY KEY CLUSTERED ([RowID])
GO

CREATE TABLE [dbo].[mRoleProgDtl]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wRoleCd] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wProgCd] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wValue] [nvarchar] (2000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mRoleProgDtl] ADD CONSTRAINT [PK_mRoleProgDtl] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

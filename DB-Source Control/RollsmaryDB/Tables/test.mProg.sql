CREATE TABLE [test].[mProg]
(
[wProgCd] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wParentCd] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCTitle] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wETitle] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wPath] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAdd] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wUpd] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wDel] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wExp] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wPnt] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wInMenu] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wInRoleDef] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSort] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCrtBy] [bigint] NULL,
[wCrtDt] [datetime2] NULL,
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__mProg__wUpdDt__289E67CE] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
ALTER TABLE [test].[mProg] ADD CONSTRAINT [PK__mProg__A61F2BB747257254] PRIMARY KEY CLUSTERED  ([wProgCd]) ON [OLTP_DFG]
GO

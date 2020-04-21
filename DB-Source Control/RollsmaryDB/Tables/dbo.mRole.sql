CREATE TABLE [dbo].[mRole]
(
[RowID] [bigint] NOT NULL CONSTRAINT [DF__mRole__RowID__422F5895] DEFAULT ((0)),
[wCompNo] [int] NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRoleCd] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wTitle] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wLineGrp] [nvarchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mRole__wLineGrp] DEFAULT (''),
[wCrtBy] [bigint] NULL,
[wCrtDt] [datetime2] NULL CONSTRAINT [DF__mRole__wCrtDt__4417A107] DEFAULT ([dbo].[fnUTC8Now]()),
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__mRole__wUpdDt__450BC540] DEFAULT ([dbo].[fnUTC8Now]()),
[wCheckActionMode] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mRole_wStatus] DEFAULT ('A')
) ON [OLTP_DFG]
WITH
(
DATA_COMPRESSION = PAGE
)
GO
ALTER TABLE [dbo].[mRole] ADD CONSTRAINT [PK_mRole] PRIMARY KEY CLUSTERED  ([RowID]) WITH (DATA_COMPRESSION = PAGE) ON [OLTP_DFG]
GO

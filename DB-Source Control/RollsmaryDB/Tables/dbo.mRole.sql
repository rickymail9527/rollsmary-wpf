CREATE TABLE [dbo].[mRole]
(
[RowID] [bigint] NOT NULL CONSTRAINT [DF__tmp_ms_xx__RowID__434D9A00] DEFAULT ((0)),
[wCompNo] [int] NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRoleCd] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wTitle] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wLineGrp] [nvarchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mRole__wLineGrp] DEFAULT (''),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mRole_wStatus] DEFAULT ('A'),
[wCrtBy] [bigint] NULL,
[wCrtDt] [datetime2] NULL CONSTRAINT [DF__mRole__wCrtDt__5D56B96F] DEFAULT ([dbo].[fnUTC8Now]()),
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__mRole__wUpdDt__5E4ADDA8] DEFAULT ([dbo].[fnUTC8Now]()),
[wCheckActionMode] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[mRole] ADD CONSTRAINT [PK_mRole] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
EXEC sp_addextendedproperty N'MS_Description', N'A/T  OP#35774   權限加停用 ', 'SCHEMA', N'dbo', 'TABLE', N'mRole', 'COLUMN', N'wStatus'
GO

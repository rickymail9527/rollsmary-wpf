CREATE TABLE [dbo].[PreferenceTran]
(
[RowID] [bigint] NOT NULL,
[RefTable] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RefRid] [bigint] NOT NULL,
[PreferenceRID] [bigint] NOT NULL,
[PreferenceType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[IsLike] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[IsOther] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RecValue] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RecValueNum] [numeric] (22, 6) NOT NULL,
[Remark] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[SysPage] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[UpdBy] [bigint] NOT NULL,
[UpdDT] [datetime2] NOT NULL,
[UUID] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__Preference__UUID__4167B393] DEFAULT (''),
[DeptCode] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__Preferenc__DeptC__425BD7CC] DEFAULT ('')
)
GO
ALTER TABLE [dbo].[PreferenceTran] ADD CONSTRAINT [PK_PreferenceTran] PRIMARY KEY CLUSTERED  ([RowID])
GO
CREATE NONCLUSTERED INDEX [PreferenceTran_idx01] ON [dbo].[PreferenceTran] ([RefTable], [RefRid])
GO
CREATE NONCLUSTERED INDEX [PreferenceTran_idx02] ON [dbo].[PreferenceTran] ([SysPage], [DeptCode])
GO

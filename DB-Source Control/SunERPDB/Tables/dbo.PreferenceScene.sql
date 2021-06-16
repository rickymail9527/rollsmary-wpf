CREATE TABLE [dbo].[PreferenceScene]
(
[RowID] [bigint] NOT NULL,
[DeptRID] [bigint] NOT NULL CONSTRAINT [DF_PreferenceScene_DeptRID] DEFAULT ((0)),
[DeptCode] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PreferenceScene_DeptCode] DEFAULT (''),
[SysPage] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PreferenceScene_SysPage] DEFAULT (''),
[SceneName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PreferenceScene_SceneName] DEFAULT (''),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PreferenceScene_RecStatus] DEFAULT ('A'),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_PreferenceScene_UpdBy] DEFAULT ((0)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_PreferenceScene_UpdDT] DEFAULT ([dbo].[fnUTC8Now]()),
[CrtBy] [bigint] NOT NULL CONSTRAINT [DF_PreferenceScene_CrtBy] DEFAULT ((0)),
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_PreferenceScene_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]())
)
GO
ALTER TABLE [dbo].[PreferenceScene] ADD CONSTRAINT [PK_PreferenceScene] PRIMARY KEY CLUSTERED  ([RowID])
GO
CREATE NONCLUSTERED INDEX [PreferenceScene_idx01] ON [dbo].[PreferenceScene] ([DeptCode], [SysPage])
GO

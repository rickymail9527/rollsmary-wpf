CREATE TABLE [dbo].[PreferenceSceneDtl]
(
[RowID] [bigint] NOT NULL,
[PreferenceSceneRID] [bigint] NOT NULL,
[PreferenceSettingRID] [bigint] NOT NULL CONSTRAINT [DF_PreferenceSceneDtl_PreferenceSettingRID] DEFAULT ((0)),
[ShowType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[PageNo] [int] NOT NULL,
[PageType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[IsShow] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[IsReadOnly] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[IsMust] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[IsSingle] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RecSeq] [int] NOT NULL,
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PreferenceSceneDtl_RecStatus] DEFAULT ('A'),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_PreferenceSceneDtl_UpdBy] DEFAULT ((0)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_PreferenceSceneDtl_UpdDT] DEFAULT ([dbo].[fnUTC8Now]()),
[CrtBy] [bigint] NOT NULL CONSTRAINT [DF_PreferenceSceneDtl_CrtBy] DEFAULT ((0)),
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_PreferenceSceneDtl_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]())
)
GO
ALTER TABLE [dbo].[PreferenceSceneDtl] ADD CONSTRAINT [PK_PreferenceSceneDtl] PRIMARY KEY CLUSTERED  ([RowID])
GO
CREATE NONCLUSTERED INDEX [PreferenceSceneDtl_idx01] ON [dbo].[PreferenceSceneDtl] ([PreferenceSceneRID])
GO
CREATE NONCLUSTERED INDEX [PreferenceSceneDtl_idx02] ON [dbo].[PreferenceSceneDtl] ([PreferenceSettingRID])
GO

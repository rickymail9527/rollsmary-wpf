CREATE TABLE [dbo].[PreferenceSetting]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[PreferenceCd] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[ParentCd] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[PreferenceLevel] [int] NOT NULL CONSTRAINT [DF_PreferenceSetting_PreferenceLevel] DEFAULT ((0)),
[Dislike] [tinyint] NOT NULL CONSTRAINT [DF_PreferenceSetting_Dislike] DEFAULT ((0)),
[IsTextInput] [tinyint] NOT NULL CONSTRAINT [DF_PreferenceSettings_IsTextInput] DEFAULT ((0)),
[AcceptMultiple] [tinyint] NOT NULL CONSTRAINT [DF_PreferenceSettings_AcceptMultiple] DEFAULT ((0)),
[IsOthers] [tinyint] NOT NULL CONSTRAINT [DF_PreferenceSettings_IsOthers] DEFAULT ((0)),
[CName] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[EName] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[SeqNo] [int] NOT NULL,
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PreferenceSettings_Status] DEFAULT ('A'),
[CrtTimestamp] [datetime2] NOT NULL,
[UpdDT] [datetime2] NOT NULL,
[UpdBy] [bigint] NOT NULL,
[CrtBy] [bigint] NOT NULL CONSTRAINT [DF_PreferenceSettings_CrtBy] DEFAULT ((0))
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[PreferenceSetting] ADD CONSTRAINT [PK_PreferenceSetting] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

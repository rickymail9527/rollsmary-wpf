CREATE TABLE [dbo].[PreferenceDept]
(
[RowID] [bigint] NOT NULL,
[PreferenceSettingRID] [bigint] NOT NULL CONSTRAINT [DF_PreferenceDept_PreferenceSettingRID] DEFAULT ((0)),
[DeptRID] [bigint] NOT NULL CONSTRAINT [DF_PreferenceDept_DeptRID] DEFAULT ((0)),
[IsView] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PreferenceDept_IsView] DEFAULT ('N'),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PreferenceDept_RecStatus] DEFAULT ('A'),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_PreferenceDept_UpdBy] DEFAULT ((0)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_PreferenceDept_UpdDT] DEFAULT ([dbo].[fnUTC8Now]()),
[CrtBy] [bigint] NOT NULL CONSTRAINT [DF_PreferenceDept_CrtBy] DEFAULT ((0)),
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_PreferenceDept_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[DeptCode] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PreferenceDept_DeptCode] DEFAULT ('')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[PreferenceDept] ADD CONSTRAINT [PK_PreferenceDept] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

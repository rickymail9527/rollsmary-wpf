CREATE TABLE [dbo].[SMSDisplayType]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[RecSource] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_SMSDisplayType_RecSource] DEFAULT (''),
[DisplayType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Title] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Category] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_SMSDisplayType_Category] DEFAULT (''),
[Seq] [int] NOT NULL CONSTRAINT [DF_SMSDisplayType_Seq] DEFAULT ((0)),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL,
[CrtBy] [bigint] NOT NULL,
[UpdDT] [datetime2] NOT NULL,
[UpdBy] [bigint] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[SMSDisplayType] ADD CONSTRAINT [PK__SMSDispl__FFEE7451ADBF80C9] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

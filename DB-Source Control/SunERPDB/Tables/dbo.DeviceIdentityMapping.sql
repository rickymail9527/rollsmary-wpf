CREATE TABLE [dbo].[DeviceIdentityMapping]
(
[RowID] [bigint] NOT NULL,
[IdentityType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[ReferTable] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[ReferRID] [bigint] NOT NULL,
[DialCode] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_DeviceIdentityMapping_DialCode] DEFAULT (''),
[Tel] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_DeviceIdentityMapping_Tel] DEFAULT (''),
[Model] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [D_DeviceIdentityMapping_Model] DEFAULT (''),
[DeviceID] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[UpdBy] [bigint] NOT NULL,
[UpdDt] [datetime2] NOT NULL,
[CrtBy] [bigint] NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[DeviceIdentityMapping] ADD CONSTRAINT [PK_DeviceIdentityMapping] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
EXEC sp_addextendedproperty N'MS_Description', N'POKER', 'SCHEMA', N'dbo', 'TABLE', N'DeviceIdentityMapping', 'COLUMN', N'IdentityType'
GO

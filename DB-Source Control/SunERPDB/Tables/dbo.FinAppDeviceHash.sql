CREATE TABLE [dbo].[FinAppDeviceHash]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[DeviceType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_FinAppDeviceHash_DeviceType] DEFAULT (''),
[Hash] [varchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_FinAppDeviceHash_Hash] DEFAULT ('')
)
GO
ALTER TABLE [dbo].[FinAppDeviceHash] ADD CONSTRAINT [PK_FinAppDeviceHash] PRIMARY KEY CLUSTERED  ([RowID])
GO

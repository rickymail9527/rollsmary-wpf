CREATE TABLE [dbo].[FinAppRefreshToken]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[CrtTimestamp] [datetime2] NOT NULL,
[AppsId] [varchar] (80) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_FinAppRefreshToken_AppsId] DEFAULT (''),
[DialCode] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Tel] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_FinAppRefreshToken_Tel] DEFAULT (''),
[HashKey] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_FinAppRefreshToken_HashKey] DEFAULT (''),
[DeviceName] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_FinAppRefreshToken_DeviceName] DEFAULT (N''),
[DeviceType] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_FinAppRefreshToken_DeviceType] DEFAULT (N''),
[TokenUID] [nvarchar] (256) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_FinAppRefreshToken_RecStatus] DEFAULT ('T'),
[IsPrivateMode] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_FinAppRefreshToken_ＩsPrivateMode] DEFAULT ('N'),
[ExpireDateTime] [datetime2] NOT NULL,
[ExpireReasonCd] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_FinAppRefreshToken_ExpireReasonCd] DEFAULT ('0'),
[UpdDT] [datetime2] NOT NULL,
[AppType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_FinAppRefreshToken_AppType] DEFAULT ('MACAU')
)
GO
ALTER TABLE [dbo].[FinAppRefreshToken] ADD CONSTRAINT [PK_FinAppRefreshToken] PRIMARY KEY CLUSTERED ([RowID])
GO

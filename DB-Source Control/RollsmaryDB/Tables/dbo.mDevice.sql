CREATE TABLE [dbo].[mDevice]
(
[RowID] [bigint] NOT NULL,
[wDeviceID] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCompNo] [int] NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mDevice_wCageCodeIn] DEFAULT ('0'),
[wUsageType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wDeviceType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRemarks] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF_mDevice_wCurDateTime] DEFAULT ('2015-01-01'),
[wUpdBy] [bigint] NOT NULL CONSTRAINT [DF_mDevice_wUpdBy] DEFAULT ((0)),
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF_mDevice_wUpdDt] DEFAULT ('2015-01-01'),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mDevice_wStatus] DEFAULT ('A')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mDevice] ADD CONSTRAINT [PK_mDevice] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

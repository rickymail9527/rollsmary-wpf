CREATE TABLE [dbo].[mLicense]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wCompNo] [int] NOT NULL,
[wLineGrp] [nvarchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mLicense__wLineGrp] DEFAULT (''),
[wIP] [varchar] (23) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wMacAddr] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mLicense__wMacAd__470AB2F9] DEFAULT (''),
[wExpiryDt] [datetime2] (6) NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mLicense__wStatu__45226A87] DEFAULT ('A'),
[wUpdBy] [bigint] NOT NULL CONSTRAINT [DF__mLicense__wUpdBy__46168EC0] DEFAULT ((0)),
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__mLicense__wUpdDt__2512604C] DEFAULT ([dbo].[fnUTC8Now]()),
[wMachineName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wMachineCode] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[mLicense] ADD CONSTRAINT [mLicense_pk] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO

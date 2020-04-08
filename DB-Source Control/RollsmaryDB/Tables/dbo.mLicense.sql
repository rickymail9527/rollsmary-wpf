CREATE TABLE [dbo].[mLicense]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wCompNo] [int] NOT NULL,
[wLineGrp] [nvarchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mLicense__wLineGrp] DEFAULT (''),
[wIP] [varchar] (23) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wMacAddr] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mLicense__wMacAd__0FC3D459] DEFAULT (''),
[wExpiryDt] [datetime2] (6) NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mLicense__wStatu__10B7F892] DEFAULT ('A'),
[wUpdBy] [bigint] NOT NULL CONSTRAINT [DF__mLicense__wUpdBy__11AC1CCB] DEFAULT ((0)),
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__mLicense__wUpdDt__12A04104] DEFAULT ([dbo].[fnUTC8Now]()),
[wMachineName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wMachineCode] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mLicense] ADD CONSTRAINT [mLicense_pk] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

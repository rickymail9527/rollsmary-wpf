CREATE TABLE [dbo].[mVoucher]
(
[RowID] [bigint] NOT NULL,
[wCounterRID] [bigint] NOT NULL,
[wCorporateRID] [bigint] NOT NULL,
[wVoucherRefNo] [bigint] NOT NULL,
[wVoucherType] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mVoucher_wVoucherType] DEFAULT (''),
[wVoucherValue] [decimal] (18, 4) NOT NULL,
[wVoucherCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRemark] [nvarchar] (300) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF_mVoucher_wRemark] DEFAULT (''),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mVoucher_wStatus_1] DEFAULT ('A'),
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF_mVoucher_wUpdDt] DEFAULT ([dbo].[fnUTC8Now]()),
[wVoucherStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mVoucher_wStatus] DEFAULT ('A')
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[mVoucher] ADD CONSTRAINT [PK_mVoucher] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO

CREATE TABLE [dbo].[eContactTran]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL,
[wRefNo] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wLocation] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eContactTran_wLocation] DEFAULT (N''),
[wDeptCd] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eContactTran_wDeptCd] DEFAULT (''),
[wCategoryCd] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wExpAmount] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eContactTran_wExpAmount] DEFAULT ((0)),
[wExpAmountCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wDateFrom] [datetime2] NOT NULL,
[wDateTo] [datetime2] NOT NULL,
[wIsFullDay] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eContactTran_wIsFullDay] DEFAULT ('N'),
[wContactStatus] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRemark] [nvarchar] (4000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eContactTran_wCancelRemark] DEFAULT (''),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eContactTran_wStatus] DEFAULT ('A'),
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wContactTypeName] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eContactTran_wContactTypeName] DEFAULT (''),
[wReason] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eContactTran_wReason] DEFAULT (''),
[wPurpose] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eContactTran_wPurpose] DEFAULT (''),
[wAdviceRid] [bigint] NOT NULL CONSTRAINT [DF_eContactTran_wAdviceRid] DEFAULT ((0)),
[wPeriod] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eContactTran_wPeriod] DEFAULT (''),
[wApprover] [bigint] NOT NULL CONSTRAINT [DF_eContactTran_wApprover] DEFAULT ((0)),
[wRegion] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eContactTran_wRegion] DEFAULT (''),
[wAssistantDt] [datetime2] NULL,
[wApproverDt] [datetime2] NULL,
[wSubCategoryCd] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eContactT__wSubC__3B8D47FE] DEFAULT ('')
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[eContactTran] ADD CONSTRAINT [PK_eContactTran] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO
CREATE NONCLUSTERED INDEX [PI_eContactTran01] ON [dbo].[eContactTran] ([wContactStatus]) INCLUDE ([wCategoryCd], [wContactTypeName], [wDateFrom], [wDateTo], [wDeptCd], [wLocation]) ON [CRM_IDX]
GO
CREATE NONCLUSTERED INDEX [IdxNC_eContactTran_wUpdDt] ON [dbo].[eContactTran] ([wUpdDt]) ON [CRM_DATA]
GO
EXEC sp_addextendedproperty N'MS_Description', N'意見需求編號', 'SCHEMA', N'dbo', 'TABLE', N'eContactTran', 'COLUMN', N'wAdviceRid'
GO
EXEC sp_addextendedproperty N'MS_Description', N'批准經理', 'SCHEMA', N'dbo', 'TABLE', N'eContactTran', 'COLUMN', N'wApprover'
GO
EXEC sp_addextendedproperty N'MS_Description', N'經理交報告日期', 'SCHEMA', N'dbo', 'TABLE', N'eContactTran', 'COLUMN', N'wApproverDt'
GO
EXEC sp_addextendedproperty N'MS_Description', N'助理交報告日期', 'SCHEMA', N'dbo', 'TABLE', N'eContactTran', 'COLUMN', N'wAssistantDt'
GO
EXEC sp_addextendedproperty N'MS_Description', N'時段', 'SCHEMA', N'dbo', 'TABLE', N'eContactTran', 'COLUMN', N'wPeriod'
GO
EXEC sp_addextendedproperty N'MS_Description', N'效益', 'SCHEMA', N'dbo', 'TABLE', N'eContactTran', 'COLUMN', N'wPurpose'
GO
EXEC sp_addextendedproperty N'MS_Description', N'應酬原因', 'SCHEMA', N'dbo', 'TABLE', N'eContactTran', 'COLUMN', N'wReason'
GO
EXEC sp_addextendedproperty N'MS_Description', N'地區', 'SCHEMA', N'dbo', 'TABLE', N'eContactTran', 'COLUMN', N'wRegion'
GO

CREATE TABLE [dbo].[eSMSDtl]
(
[RowID] [bigint] NOT NULL,
[wRefRowID] [bigint] NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wTel] [varchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NULL CONSTRAINT [DF__eSMSDtl__wTel__3A84152C] DEFAULT (''),
[wSendDateTime] [datetime2] NULL DEFAULT ([dbo].[fnUTC8Now]()),
[wStatus] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wTranID] [varchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wReportDateTime] [datetime2] NULL,
[wDoneDateTime] [datetime2] NULL,
[wLang] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eSMSDtl__wLang__5132705A] DEFAULT (''),
[wSeqNo] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAppsID] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAppsStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAppReadStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSendSMS] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eSMSDtl__wSendSM__5DF90549] DEFAULT (''),
[wSMSProvider] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wArchive] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL DEFAULT ('N')
)
GO
ALTER TABLE [dbo].[eSMSDtl] ADD CONSTRAINT [PK__eSMSDtl__171946B0] PRIMARY KEY CLUSTERED ([RowID])
GO
CREATE NONCLUSTERED INDEX [PI_eSMSDtl01] ON [dbo].[eSMSDtl] ([wRefRowID], [wTranID], [wSeqNo]) INCLUDE ([wStatus])
GO
CREATE NONCLUSTERED INDEX [PI_eSMSDtl02] ON [dbo].[eSMSDtl] ([wTel], [wSendDateTime])
GO

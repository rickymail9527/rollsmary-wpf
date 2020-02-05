CREATE TABLE [dbo].[mServiceCounter]
(
[RowID] [bigint] NOT NULL,
[wCode] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wName] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSmsRoomID] [int] NULL,
[wRollexCompNo] [int] NOT NULL,
[wRegion] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wDefaultHotelCode] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCurrCode] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF_mServiceCounter_wRemark] DEFAULT (''),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mServiceCounter_wStatus] DEFAULT ('A'),
[wSeqNo] [int] NOT NULL CONSTRAINT [DF_mServiceCounter_wSeqNo] DEFAULT ((1)),
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wSMSName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mServiceCounter_wSMSName] DEFAULT (''),
[wCollectionPointCd] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mServiceCounter_wCollectionPointRid] DEFAULT (''),
[wStoreAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mServiceCounter_wStoreAgentCodeIn] DEFAULT (''),
[wHandlingFee] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_mServiceCounter_wHandlingFee] DEFAULT ((0)),
[wAddress] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wTransferSMSName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mServiceC__wTran__53B9D74A] DEFAULT ('')
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[mServiceCounter] ADD CONSTRAINT [PK_mServiceCounter] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO
EXEC sp_addextendedproperty N'MS_Description', N'轉賬SMS名稱', 'SCHEMA', N'dbo', 'TABLE', N'mServiceCounter', 'COLUMN', N'wTransferSMSName'
GO

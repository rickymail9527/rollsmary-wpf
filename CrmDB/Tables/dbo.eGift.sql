CREATE TABLE [dbo].[eGift]
(
[RowID] [bigint] NOT NULL,
[wRefBookingRid] [bigint] NOT NULL CONSTRAINT [DF_eGift_wRefBookingRid] DEFAULT ((-1)),
[wRefTableName] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eGift_wRefTableName] DEFAULT (''),
[wRefTableRid] [bigint] NOT NULL CONSTRAINT [DF_eGift_wRefStockSalesDtlRid] DEFAULT ((-1)),
[wOriActionType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eGift_wOriActionType] DEFAULT (''),
[wReqCounterRid] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL CONSTRAINT [DF_eGift_wCompNo] DEFAULT ((0)),
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wReqDeptCd] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wReqStaffRid] [bigint] NOT NULL CONSTRAINT [DF_eGift_wReqStaffRid] DEFAULT ((-1)),
[wReqAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wDate] [date] NOT NULL,
[wRecipient] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRecipientAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eGift_wRecipientAgentCodeIn] DEFAULT (''),
[wCurrCode] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAmount] [numeric] (18, 4) NOT NULL,
[wType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSubType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wIsReceived] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eGift_wIsReceived] DEFAULT ('N'),
[wRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wEventCodeRid] [bigint] NOT NULL CONSTRAINT [DF_eGift_wEventCodeRid] DEFAULT ((-1)),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eGift_wStatus] DEFAULT ('A'),
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wReasonCd] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eGift_wReasonCd] DEFAULT (''),
[wDebitCounterRid] [bigint] NOT NULL,
[wCost] [numeric] (18, 4) NULL
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[eGift] ADD CONSTRAINT [PK_eGift] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO
CREATE NONCLUSTERED INDEX [PI_eGift_01] ON [dbo].[eGift] ([wReqAgentCodeIn], [wStatus], [wDate]) ON [CRM_DATA]
GO
EXEC sp_addextendedproperty N'MS_Description', N'扣數櫃台', 'SCHEMA', N'dbo', 'TABLE', N'eGift', 'COLUMN', N'wDebitCounterRid'
GO
EXEC sp_addextendedproperty N'MS_Description', N'Corresponding RowID of the booking record', 'SCHEMA', N'dbo', 'TABLE', N'eGift', 'COLUMN', N'wRefBookingRid'
GO
EXEC sp_addextendedproperty N'MS_Description', N'Corresponding data table name', 'SCHEMA', N'dbo', 'TABLE', N'eGift', 'COLUMN', N'wRefTableName'
GO
EXEC sp_addextendedproperty N'MS_Description', N'Corresponding RowID of the data table record', 'SCHEMA', N'dbo', 'TABLE', N'eGift', 'COLUMN', N'wRefTableRid'
GO

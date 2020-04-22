CREATE TABLE [dbo].[eGift]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL CONSTRAINT [DF_eGift_wCompNo] DEFAULT ((0)),
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wReqDeptCd] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRefTableRid] [bigint] NOT NULL CONSTRAINT [DF_eGift_wRefStockSalesDtlRid] DEFAULT ((-1)),
[wReqAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wDate] [date] NOT NULL,
[wRecipient] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurrCode] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAmount] [numeric] (18, 4) NOT NULL,
[wType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSubType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRefBookingRid] [bigint] NOT NULL CONSTRAINT [DF_eGift_wRefBookingRid] DEFAULT ((-1)),
[wReqCounterRid] [bigint] NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eGift_wStatus] DEFAULT ('A'),
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wRefTableName] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eGift_wRefTableName] DEFAULT (''),
[wOriActionType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eGift_wOriActionType] DEFAULT (''),
[wReqStaffRid] [bigint] NOT NULL CONSTRAINT [DF_eGift_wReqStaffRid] DEFAULT ((-1)),
[wEventCodeRid] [bigint] NOT NULL CONSTRAINT [DF_eGift_wEventCodeRid] DEFAULT ((-1)),
[wRecipientAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eGift_wRecipientAgentCodeIn] DEFAULT (''),
[wReasonCd] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eGift_wReasonCd] DEFAULT (''),
[wIsReceived] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eGift_wIsReceived] DEFAULT ('N'),
[wDebitCounterRid] [bigint] NOT NULL,
[wCost] [numeric] (18, 4) NULL
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[eGift] ADD CONSTRAINT [PK_eGift] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO
CREATE NONCLUSTERED INDEX [PI_eGift_01] ON [dbo].[eGift] ([wReqAgentCodeIn], [wStatus], [wDate]) ON [CRM_IDX]
GO

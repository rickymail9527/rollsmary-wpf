CREATE TABLE [dbo].[ePointsTradingHistory]
(
[RowID] [bigint] NOT NULL,
[wPointsTradingRid] [bigint] NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wPointsType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wTradingType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wDiscountRatio] [numeric] (18, 4) NOT NULL,
[wPoint] [numeric] (18, 4) NOT NULL,
[wTradingDate] [date] NOT NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wMoneyAmt] [numeric] (18, 4) NOT NULL,
[wProfit] [numeric] (18, 4) NOT NULL,
[wPaymentStatus] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRemark] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_ePointsTradingHistory_wRemark] DEFAULT (''),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wDelReason] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wPaymentTime] [datetime2] NULL
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[ePointsTradingHistory] ADD CONSTRAINT [PK_ePointsTradingHistory] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO
EXEC sp_addextendedproperty N'MS_Description', N'刪除原因', 'SCHEMA', N'dbo', 'TABLE', N'ePointsTradingHistory', 'COLUMN', N'wDelReason'
GO

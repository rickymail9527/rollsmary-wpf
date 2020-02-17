CREATE TABLE [dbo].[eUpdateFerryAndHeliCost]
(
[RowID] [bigint] NOT NULL,
[wRouteID] [bigint] NOT NULL,
[wVehicleType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStartDate] [date] NOT NULL,
[wEndDate] [date] NOT NULL,
[wTicketType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wClassCd] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSellingAmt] [numeric] (18, 4) NOT NULL,
[wRate] [numeric] (18, 4) NOT NULL,
[wTax] [numeric] (18, 4) NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eUpdateFerryAndHeliCost_wStatus] DEFAULT ('Y'),
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wCurrCode] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wPrice] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eUpdateFerryAndHeliCost_wPrice] DEFAULT ((0)),
[wRebatePrice] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eUpdateFe__wReba__44F6B6A7] DEFAULT ((0)),
[wCalculateCostWay] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eUpdateFe__wCalc__30709B0D] DEFAULT ('')
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[eUpdateFerryAndHeliCost] ADD CONSTRAINT [PK_eUpdateFerryAndHeliCost] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO
EXEC sp_addextendedproperty N'MS_Description', N'成本計算方式', 'SCHEMA', N'dbo', 'TABLE', N'eUpdateFerryAndHeliCost', 'COLUMN', N'wCalculateCostWay'
GO
EXEC sp_addextendedproperty N'MS_Description', N'LookUp Table, (refer to FERRY_CLASS)   Helicopter has no wClassCd', 'SCHEMA', N'dbo', 'TABLE', N'eUpdateFerryAndHeliCost', 'COLUMN', N'wClassCd'
GO
EXEC sp_addextendedproperty N'MS_Description', N'Enable End Date if it is a special period  ', 'SCHEMA', N'dbo', 'TABLE', N'eUpdateFerryAndHeliCost', 'COLUMN', N'wEndDate'
GO
EXEC sp_addextendedproperty N'MS_Description', N'Rate from supplier', 'SCHEMA', N'dbo', 'TABLE', N'eUpdateFerryAndHeliCost', 'COLUMN', N'wRate'
GO
EXEC sp_addextendedproperty N'MS_Description', N'Selling Price ', 'SCHEMA', N'dbo', 'TABLE', N'eUpdateFerryAndHeliCost', 'COLUMN', N'wSellingAmt'
GO
EXEC sp_addextendedproperty N'MS_Description', N'refer to LookUp.COMMON_STATUS', 'SCHEMA', N'dbo', 'TABLE', N'eUpdateFerryAndHeliCost', 'COLUMN', N'wStatus'
GO
EXEC sp_addextendedproperty N'MS_Description', N'Tax from supplier ', 'SCHEMA', N'dbo', 'TABLE', N'eUpdateFerryAndHeliCost', 'COLUMN', N'wTax'
GO
EXEC sp_addextendedproperty N'MS_Description', N'LookUp Table, (refer to FERRY_TICKET_TYPE)', 'SCHEMA', N'dbo', 'TABLE', N'eUpdateFerryAndHeliCost', 'COLUMN', N'wTicketType'
GO
EXEC sp_addextendedproperty N'MS_Description', N'HELI, FERRY', 'SCHEMA', N'dbo', 'TABLE', N'eUpdateFerryAndHeliCost', 'COLUMN', N'wVehicleType'
GO

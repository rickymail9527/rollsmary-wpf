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
[wRebatePrice] [numeric] (18, 4) NOT NULL DEFAULT ((0)),
[wCalculateCostWay] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eUpdateFe__wCalc__30709B0D] DEFAULT ('')
)
GO
ALTER TABLE [dbo].[eUpdateFerryAndHeliCost] ADD CONSTRAINT [PK_eUpdateFerryAndHeliCost] PRIMARY KEY CLUSTERED  ([RowID])
GO

CREATE TABLE [dbo].[eTicketPricing]
(
[RowID] [bigint] NOT NULL,
[wVehicleType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wTicketType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF_eTicketPricing_wTicketType] DEFAULT ('FERRY'),
[wClassCd] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wIsSpecialPeriod] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_Table1_wIsSpecial] DEFAULT ('N'),
[wCurrCode] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAmount] [numeric] (18, 4) NOT NULL,
[wCost] [numeric] (18, 4) NOT NULL,
[wHandlingFee] [numeric] (18, 4) NULL CONSTRAINT [DF_eTicketPricing_wHandlingFee] DEFAULT ((0)),
[wStartDate] [date] NOT NULL,
[wEndDate] [date] NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTicketPricing_wStatus] DEFAULT ('Y'),
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wRouteId] [bigint] NOT NULL,
[wCharteredAmount] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eTicketPricing_wCharteredAmount_1] DEFAULT ((-1)),
[wCharteredCost] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eTicketPricing_wCharteredCost_1] DEFAULT ((-1)),
[wCharteredHandlingFee] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eTicketPricing_wCharteredHandlingFee_1] DEFAULT ((-1))
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[eTicketPricing] ADD CONSTRAINT [PK_eTicketPricing] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[eTicketPricing] WITH NOCHECK ADD CONSTRAINT [FK_eTicketPricing_mRoute] FOREIGN KEY ([wRouteId]) REFERENCES [dbo].[mRoute] ([RowID])
GO
EXEC sp_addextendedproperty N'MS_Description', N'LookUp Table, (refer to FERRY_CLASS)', 'SCHEMA', N'dbo', 'TABLE', N'eTicketPricing', 'COLUMN', N'wClassCd'
GO
EXEC sp_addextendedproperty N'MS_Description', N'LookUp Table (refer to CURRENCY)', 'SCHEMA', N'dbo', 'TABLE', N'eTicketPricing', 'COLUMN', N'wCurrCode'
GO
EXEC sp_addextendedproperty N'MS_Description', N'Enable only if the period is special', 'SCHEMA', N'dbo', 'TABLE', N'eTicketPricing', 'COLUMN', N'wEndDate'
GO
EXEC sp_addextendedproperty N'MS_Description', N'Fee for edit booking ', 'SCHEMA', N'dbo', 'TABLE', N'eTicketPricing', 'COLUMN', N'wHandlingFee'
GO
EXEC sp_addextendedproperty N'MS_Description', N'refer to LookUp.COMMON_STATUS', 'SCHEMA', N'dbo', 'TABLE', N'eTicketPricing', 'COLUMN', N'wStatus'
GO
EXEC sp_addextendedproperty N'MS_Description', N'LookUp Table, (refer to FERRY_TICKET_TYPE)', 'SCHEMA', N'dbo', 'TABLE', N'eTicketPricing', 'COLUMN', N'wTicketType'
GO
EXEC sp_addextendedproperty N'MS_Description', N'FERRY/HELI', 'SCHEMA', N'dbo', 'TABLE', N'eTicketPricing', 'COLUMN', N'wVehicleType'
GO

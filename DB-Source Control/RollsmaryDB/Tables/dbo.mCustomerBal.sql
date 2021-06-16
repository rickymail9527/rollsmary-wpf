CREATE TABLE [dbo].[mCustomerBal]
(
[wCustomerRID] [bigint] NOT NULL CONSTRAINT [DF__mCustomer__wCust__3B1846B2] DEFAULT (''),
[wCompNo] [int] NOT NULL,
[wTelBChip] [numeric] (18, 6) NOT NULL CONSTRAINT [DF__mCustomer__wTelB__3C0C6AEB] DEFAULT ((0)),
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mCustomer__wCurrCode] DEFAULT (N'HKD'),
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wChip_Store] [numeric] (18, 6) NOT NULL CONSTRAINT [DF_mCustomerBal_wCustChip_Store] DEFAULT ((0)),
[wChip_Win] [numeric] (18, 6) NOT NULL CONSTRAINT [DF_mCustomerBal_wCustChip_Store1] DEFAULT ((0)),
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mCustomerBal_wCageCodeIn] DEFAULT ('')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mCustomerBal] ADD CONSTRAINT [PK_mCustomerBal] PRIMARY KEY CLUSTERED  ([wCustomerRID], [wCompNo], [wCurrCode], [wAgentCodeIn], [wCageCodeIn]) ON [OLTP_DFG]
GO

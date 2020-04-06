CREATE TABLE [dbo].[mCustomerBal]
(
[wCustomerRID] [bigint] NOT NULL CONSTRAINT [DF__mCustomer__wCust__6DC22B62] DEFAULT (''),
[wCompNo] [int] NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mCustomerBal_wCageCodeIn] DEFAULT (''),
[wTelBChip] [numeric] (18, 6) NOT NULL CONSTRAINT [DF__mCustomer__wTelB__6EB64F9B] DEFAULT ((0)),
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mCustomer__wCurrCode] DEFAULT (N'HKD'),
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wChip_Store] [numeric] (18, 6) NOT NULL CONSTRAINT [DF_mCustomerBal_wCustChip_Store] DEFAULT ((0)),
[wChip_Win] [numeric] (18, 6) NOT NULL CONSTRAINT [DF_mCustomerBal_wCustChip_Store1] DEFAULT ((0))
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[mCustomerBal] ADD CONSTRAINT [PK_mCustomerBal] PRIMARY KEY CLUSTERED  ([wCustomerRID], [wCompNo], [wCurrCode], [wAgentCodeIn], [wCageCodeIn]) ON [PRIMARY]
GO

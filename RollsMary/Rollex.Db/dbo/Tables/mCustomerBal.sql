CREATE TABLE [dbo].[mCustomerBal] (
    [wCustomerRID] BIGINT          DEFAULT ('') NOT NULL,
    [wCompNo]      INT             NOT NULL,
    [wTelBChip]    NUMERIC (18, 6) DEFAULT ((0)) NOT NULL,
    [wCurrCode]    VARCHAR (3)     CONSTRAINT [DF__mCustomer__wCurrCode] DEFAULT (N'HKD') NOT NULL,
    [wAgentCodeIn] VARCHAR (14)    NOT NULL,
    [wChip_Store]  NUMERIC (18, 6) CONSTRAINT [DF_mCustomerBal_wCustChip_Store] DEFAULT ((0)) NOT NULL,
    [wChip_Win]    NUMERIC (18, 6) CONSTRAINT [DF_mCustomerBal_wCustChip_Store1] DEFAULT ((0)) NOT NULL,
    CONSTRAINT [PK_mCustomerBal] PRIMARY KEY CLUSTERED ([wCustomerRID] ASC, [wCompNo] ASC, [wCurrCode] ASC, [wAgentCodeIn] ASC)
);










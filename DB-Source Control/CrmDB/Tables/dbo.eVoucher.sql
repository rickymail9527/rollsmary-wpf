CREATE TABLE [dbo].[eVoucher]
(
[RowID] [bigint] NOT NULL,
[wBookingRid] [bigint] NOT NULL,
[wVoucherNo] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wVoucherType] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAmount] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eVoucher_wAmount] DEFAULT ((0)),
[wCounterRid] [bigint] NOT NULL,
[wLineGrp] [nvarchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurrCode] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF_eVoucher_wRemark] DEFAULT (''),
[wTicketType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSeqNo] [int] NOT NULL CONSTRAINT [DF_eVoucher_wSeqNo] DEFAULT ((0)),
[wStatus] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eVoucher_wStatus] DEFAULT ('P'),
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wVoucherRid] [bigint] NULL
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[eVoucher] ADD CONSTRAINT [PK_eVoucher] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO
EXEC sp_addextendedproperty N'MS_Description', N'Price of Coupon', 'SCHEMA', N'dbo', 'TABLE', N'eVoucher', 'COLUMN', N'wAmount'
GO
EXEC sp_addextendedproperty N'MS_Description', N'Service Counter (refer to : M-Service Counter.Id)', 'SCHEMA', N'dbo', 'TABLE', N'eVoucher', 'COLUMN', N'wCounterRid'
GO
EXEC sp_addextendedproperty N'MS_Description', N'LookUp Table (refer to CURRENCY)', 'SCHEMA', N'dbo', 'TABLE', N'eVoucher', 'COLUMN', N'wCurrCode'
GO
EXEC sp_addextendedproperty N'MS_Description', N'Code of parnter company, EG: V, VV, Q, P ', 'SCHEMA', N'dbo', 'TABLE', N'eVoucher', 'COLUMN', N'wLineGrp'
GO
EXEC sp_addextendedproperty N'MS_Description', N'LookUp Table, (refer to FERRY_TICKET_TYPE) [1:  Company Ticket][2: Ticket][3: Company Coupon][4: Lisboa Ticket]', 'SCHEMA', N'dbo', 'TABLE', N'eVoucher', 'COLUMN', N'wTicketType'
GO
EXEC sp_addextendedproperty N'MS_Description', N'[CATER: Catering][GIFT: Gift]', 'SCHEMA', N'dbo', 'TABLE', N'eVoucher', 'COLUMN', N'wVoucherType'
GO

CREATE TABLE [dbo].[mAgentMthBalDtl]
(
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wYear] [varchar] (4) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wMonth] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wTranType] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStoreCashChip] [numeric] (18, 6) NOT NULL CONSTRAINT [DF__mAgentMth__wStor__7A993CAA] DEFAULT ((0)),
[wChip_Store] [numeric] (18, 6) NOT NULL CONSTRAINT [DF__mAgentMth__wChip__7B8D60E3] DEFAULT ((0)),
[wChip_Win] [numeric] (18, 6) NOT NULL CONSTRAINT [DF__mAgentMth__wChip__7C81851C] DEFAULT ((0)),
[wLineGrp] [nvarchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgentMth__wLine__7D75A955] DEFAULT (''),
[wChip_S_Cash] [numeric] (18, 6) NOT NULL CONSTRAINT [DF__mAgentMth__wChip__7E69CD8E] DEFAULT ((0)),
[wChip_S_CashChip] [numeric] (18, 6) NOT NULL CONSTRAINT [DF__mAgentMth__wChip__7F5DF1C7] DEFAULT ((0)),
[wChip_S_Cheque] [numeric] (18, 6) NOT NULL CONSTRAINT [DF__mAgentMth__wChip__00521600] DEFAULT ((0)),
[wChip_W_Remittance] [numeric] (18, 6) NOT NULL CONSTRAINT [DF__mAgentMth__wChip__01463A39] DEFAULT ((0)),
[wChip_W_Comm] [numeric] (18, 6) NOT NULL CONSTRAINT [DF__mAgentMth__wChip__023A5E72] DEFAULT ((0)),
[wChip_W_Win] [numeric] (18, 6) NOT NULL CONSTRAINT [DF__mAgentMth__wChip__032E82AB] DEFAULT ((0)),
[wTranCount] [int] NOT NULL CONSTRAINT [DF__mAgentMth__wTran__0422A6E4] DEFAULT ((0))
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mAgentMthBalDtl] ADD CONSTRAINT [PK_mAgentMthBalDtl_1] PRIMARY KEY CLUSTERED  ([wAgentCodeIn], [wCurrCode], [wYear], [wMonth], [wLineGrp], [wTranType]) ON [OLTP_DFG]
GO

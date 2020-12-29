CREATE TABLE [dbo].[mAgentMthBal]
(
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wYear] [varchar] (4) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wMonth] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStoreCashChip] [numeric] (18, 6) NOT NULL CONSTRAINT [DF__mAgentMth__wStor__06FF138F] DEFAULT ((0)),
[wChip_Store] [numeric] (18, 6) NOT NULL CONSTRAINT [DF__mAgentMth__wChip__07F337C8] DEFAULT ((0)),
[wChip_Win] [numeric] (18, 6) NOT NULL CONSTRAINT [DF__mAgentMth__wChip__08E75C01] DEFAULT ((0)),
[wLineGrp] [nvarchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgentMth__wLine__09DB803A] DEFAULT (''),
[wChip_S_Cash] [numeric] (18, 6) NOT NULL CONSTRAINT [DF__mAgentMth__wChip__0ACFA473] DEFAULT ((0)),
[wChip_S_CashChip] [numeric] (18, 6) NOT NULL CONSTRAINT [DF__mAgentMth__wChip__0BC3C8AC] DEFAULT ((0)),
[wChip_S_Cheque] [numeric] (18, 6) NOT NULL CONSTRAINT [DF__mAgentMth__wChip__0CB7ECE5] DEFAULT ((0)),
[wChip_W_Remittance] [numeric] (18, 6) NOT NULL CONSTRAINT [DF__mAgentMth__wChip__0DAC111E] DEFAULT ((0)),
[wChip_W_Comm] [numeric] (18, 6) NOT NULL CONSTRAINT [DF__mAgentMth__wChip__0EA03557] DEFAULT ((0)),
[wChip_W_Win] [numeric] (18, 6) NOT NULL CONSTRAINT [DF__mAgentMth__wChip__0F945990] DEFAULT ((0))
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mAgentMthBal] ADD CONSTRAINT [PK_mAgentMthBal_1] PRIMARY KEY CLUSTERED  ([wAgentCodeIn], [wCurrCode], [wYear], [wMonth], [wLineGrp]) ON [OLTP_DFG]
GO

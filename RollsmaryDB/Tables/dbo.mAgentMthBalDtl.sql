CREATE TABLE [dbo].[mAgentMthBalDtl]
(
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wYear] [varchar] (4) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wMonth] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wTranType] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStoreCashChip] [numeric] (18, 6) NOT NULL CONSTRAINT [DF__mAgentMth__wStor__3FCE47EE] DEFAULT ((0)),
[wChip_Store] [numeric] (18, 6) NOT NULL CONSTRAINT [DF__mAgentMth__wChip__40C26C27] DEFAULT ((0)),
[wChip_Win] [numeric] (18, 6) NOT NULL CONSTRAINT [DF__mAgentMth__wChip__41B69060] DEFAULT ((0)),
[wLineGrp] [nvarchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgentMth__wLine__42AAB499] DEFAULT (''),
[wChip_S_Cash] [numeric] (18, 6) NOT NULL CONSTRAINT [DF__mAgentMth__wChip__439ED8D2] DEFAULT ((0)),
[wChip_S_CashChip] [numeric] (18, 6) NOT NULL CONSTRAINT [DF__mAgentMth__wChip__4492FD0B] DEFAULT ((0)),
[wChip_S_Cheque] [numeric] (18, 6) NOT NULL CONSTRAINT [DF__mAgentMth__wChip__45872144] DEFAULT ((0)),
[wChip_W_Remittance] [numeric] (18, 6) NOT NULL CONSTRAINT [DF__mAgentMth__wChip__467B457D] DEFAULT ((0)),
[wChip_W_Comm] [numeric] (18, 6) NOT NULL CONSTRAINT [DF__mAgentMth__wChip__476F69B6] DEFAULT ((0)),
[wChip_W_Win] [numeric] (18, 6) NOT NULL CONSTRAINT [DF__mAgentMth__wChip__48638DEF] DEFAULT ((0)),
[wTranCount] [int] NOT NULL CONSTRAINT [DF__mAgentMth__wTran__4957B228] DEFAULT ((0))
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[mAgentMthBalDtl] ADD CONSTRAINT [PK_mAgentMthBalDtl_1] PRIMARY KEY CLUSTERED  ([wAgentCodeIn], [wCurrCode], [wYear], [wMonth], [wLineGrp], [wTranType]) ON [PRIMARY]
GO

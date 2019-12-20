CREATE TABLE [dbo].[mAgentMthBal]
(
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wYear] [varchar] (4) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wMonth] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStoreCashChip] [numeric] (18, 6) NOT NULL CONSTRAINT [DF__mAgentMth__wStor__4C341ED3] DEFAULT ((0)),
[wChip_Store] [numeric] (18, 6) NOT NULL CONSTRAINT [DF__mAgentMth__wChip__4D28430C] DEFAULT ((0)),
[wChip_Win] [numeric] (18, 6) NOT NULL CONSTRAINT [DF__mAgentMth__wChip__4E1C6745] DEFAULT ((0)),
[wLineGrp] [nvarchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgentMth__wLine__4F108B7E] DEFAULT (''),
[wChip_S_Cash] [numeric] (18, 6) NOT NULL CONSTRAINT [DF__mAgentMth__wChip__5004AFB7] DEFAULT ((0)),
[wChip_S_CashChip] [numeric] (18, 6) NOT NULL CONSTRAINT [DF__mAgentMth__wChip__50F8D3F0] DEFAULT ((0)),
[wChip_S_Cheque] [numeric] (18, 6) NOT NULL CONSTRAINT [DF__mAgentMth__wChip__51ECF829] DEFAULT ((0)),
[wChip_W_Remittance] [numeric] (18, 6) NOT NULL CONSTRAINT [DF__mAgentMth__wChip__52E11C62] DEFAULT ((0)),
[wChip_W_Comm] [numeric] (18, 6) NOT NULL CONSTRAINT [DF__mAgentMth__wChip__53D5409B] DEFAULT ((0)),
[wChip_W_Win] [numeric] (18, 6) NOT NULL CONSTRAINT [DF__mAgentMth__wChip__54C964D4] DEFAULT ((0))
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[mAgentMthBal] ADD CONSTRAINT [PK_mAgentMthBal_1] PRIMARY KEY CLUSTERED  ([wAgentCodeIn], [wCurrCode], [wYear], [wMonth], [wLineGrp]) ON [PRIMARY]
GO

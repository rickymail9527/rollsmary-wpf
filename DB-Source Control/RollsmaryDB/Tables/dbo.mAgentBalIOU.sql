CREATE TABLE [dbo].[mAgentBalIOU]
(
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCompNo] [int] NOT NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wIOU] [numeric] (22, 4) NOT NULL CONSTRAINT [DF__mAgentBalI__wIOU__5EEB92D4] DEFAULT ((0)),
[wCashIOU] [numeric] (22, 4) NOT NULL CONSTRAINT [DF__mAgentBal__wCash__5FDFB70D] DEFAULT ((0)),
[wOperateIOU] [numeric] (22, 4) NOT NULL CONSTRAINT [DF__mAgentBal__wOper__60D3DB46] DEFAULT ((0)),
[wForeignIOU] [numeric] (22, 4) NOT NULL CONSTRAINT [DF__mAgentBal__wFore__61C7FF7F] DEFAULT ((0)),
[wLocationGrp] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mAgentBalIOU] ADD CONSTRAINT [PK_mAgentBalIOU] PRIMARY KEY CLUSTERED  ([wAgentCodeIn], [wCompNo], [wCurrCode]) ON [OLTP_DFG]
GO

CREATE TABLE [dbo].[mAgentBalIOU]
(
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCompNo] [int] NOT NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wIOU] [numeric] (22, 4) NOT NULL CONSTRAINT [DF__tmp_ms_xx___wIOU__1079981E] DEFAULT ((0)),
[wCashIOU] [numeric] (22, 4) NOT NULL CONSTRAINT [DF__tmp_ms_xx__wCash__116DBC57] DEFAULT ((0)),
[wOperateIOU] [numeric] (22, 4) NOT NULL CONSTRAINT [DF__tmp_ms_xx__wOper__1261E090] DEFAULT ((0)),
[wForeignIOU] [numeric] (22, 4) NOT NULL CONSTRAINT [DF__tmp_ms_xx__wFore__135604C9] DEFAULT ((0)),
[wLocationGrp] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[mAgentBalIOU] ADD CONSTRAINT [PK_mAgentBalIOU] PRIMARY KEY CLUSTERED  ([wAgentCodeIn], [wCompNo], [wCurrCode]) ON [PRIMARY]
GO

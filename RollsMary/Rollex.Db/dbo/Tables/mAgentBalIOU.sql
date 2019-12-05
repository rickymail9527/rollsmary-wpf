CREATE TABLE [dbo].[mAgentBalIOU] (
    [wAgentCodeIn] VARCHAR (14)    NOT NULL,
    [wCompNo]      INT             NOT NULL,
    [wCurrCode]    VARCHAR (3)     NOT NULL,
    [wIOU]         NUMERIC (22, 4) CONSTRAINT [DF__tmp_ms_xx___wIOU__1079981E] DEFAULT ((0)) NOT NULL,
    [wCashIOU]     NUMERIC (22, 4) CONSTRAINT [DF__tmp_ms_xx__wCash__116DBC57] DEFAULT ((0)) NOT NULL,
    [wOperateIOU]  NUMERIC (22, 4) CONSTRAINT [DF__tmp_ms_xx__wOper__1261E090] DEFAULT ((0)) NOT NULL,
    [wForeignIOU]  NUMERIC (22, 4) CONSTRAINT [DF__tmp_ms_xx__wFore__135604C9] DEFAULT ((0)) NOT NULL,
    [wLocationGrp] VARCHAR (15)    NOT NULL,
    CONSTRAINT [PK_mAgentBalIOU] PRIMARY KEY CLUSTERED ([wAgentCodeIn] ASC, [wCompNo] ASC, [wCurrCode] ASC)
);








GO

CREATE TABLE [dbo].[mAgentBalRollingMth] (
    [wYearMth]                       CHAR (6)        NOT NULL,
    [wAgentCodeIn]                   VARCHAR (14)    NOT NULL,
    [wCompNo]                        INT             NOT NULL,
    [wCurrCode]                      VARCHAR (3)     NOT NULL,
    [wRolling]                       NUMERIC (22, 4) CONSTRAINT [DF__mAgentBal__wRoll__6DF7358C] DEFAULT ((0)) NOT NULL,
    [wRollingHKD]                    NUMERIC (22, 4) CONSTRAINT [DF__mAgentBal__wRoll__6EEB59C5] DEFAULT ((0)) NOT NULL,
    [wRollingKey]                    NUMERIC (22, 4) CONSTRAINT [DF__mAgentBal__wRoll__6FDF7DFE] DEFAULT ((0)) NOT NULL,
    [wRollingKeyHKD]                 NUMERIC (22, 4) CONSTRAINT [DF__mAgentBal__wRoll__70D3A237] DEFAULT ((0)) NOT NULL,
    [wRollingClosed]                 NUMERIC (22, 4) CONSTRAINT [DF__mAgentBal__wRoll__71C7C670] DEFAULT ((0)) NOT NULL,
    [wRollingClosedHKD]              NUMERIC (22, 4) CONSTRAINT [DF__mAgentBal__wRoll__72BBEAA9] DEFAULT ((0)) NOT NULL,
    [wRollingInstantSettled]         NUMERIC (22, 4) CONSTRAINT [DF__mAgentBal__wRoll__73B00EE2] DEFAULT ((0)) NOT NULL,
    [wRollingInstantSettledHKD]      NUMERIC (22, 4) CONSTRAINT [DF__mAgentBal__wRoll__74A4331B] DEFAULT ((0)) NOT NULL,
    [wRollingBPlay]                  NUMERIC (22, 4) CONSTRAINT [DF__mAgentBal__wRoll__75985754] DEFAULT ((0)) NOT NULL,
    [wRollingBPlayHKD]               NUMERIC (22, 4) CONSTRAINT [DF__mAgentBal__wRoll__768C7B8D] DEFAULT ((0)) NOT NULL,
    [wRollingInstantSettledBPlay]    NUMERIC (22, 4) CONSTRAINT [DF_mAgentBalRollingMth_wRollingInstantSettled1] DEFAULT ((0)) NOT NULL,
    [wRollingInstantSettledBPlayHKD] NUMERIC (22, 4) CONSTRAINT [DF_mAgentBalRollingMth_wRollingInstantSettledBPlay1] DEFAULT ((0)) NOT NULL,
    [wUpdDt]                         DATETIME2 (7)   CONSTRAINT [DF__mAgentBal__wUpdD__77809FC6] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wCageCodeIn]                    VARCHAR (14)    CONSTRAINT [DF_mAgentBalRollingMth_wCageCodeIn] DEFAULT ('') NOT NULL,
    CONSTRAINT [PK_mAgentBalRollingMth] PRIMARY KEY CLUSTERED ([wYearMth] ASC, [wAgentCodeIn] ASC, [wCompNo] ASC, [wCurrCode] ASC, [wCageCodeIn] ASC) ON [PRIMARY]
);














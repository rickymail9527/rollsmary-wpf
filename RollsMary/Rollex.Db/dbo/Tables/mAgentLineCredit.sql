CREATE TABLE [dbo].[mAgentLineCredit] (
    [wAgentCodeIn]         VARCHAR (14)    NOT NULL,
    [wCapitalLeftHKD]      NUMERIC (18, 4) DEFAULT ((0)) NOT NULL,
    [wFreezeLeftHKD]       NUMERIC (18, 4) DEFAULT ((0)) NOT NULL,
    [wIOU]                 NUMERIC (18, 4) DEFAULT ((0)) NOT NULL,
    [wIOUForeign]          NUMERIC (18, 4) DEFAULT ((0)) NOT NULL,
    [wIOUOperate]          NUMERIC (18, 4) DEFAULT ((0)) NOT NULL,
    [wIOUAll]              NUMERIC (18, 4) DEFAULT ((0)) NOT NULL,
    [wOverdue]             NUMERIC (18, 4) DEFAULT ((0)) NOT NULL,
    [wOverdueForeign]      NUMERIC (18, 4) DEFAULT ((0)) NOT NULL,
    [wOverdueOperate]      NUMERIC (18, 4) DEFAULT ((0)) NOT NULL,
    [wOverdueAll]          NUMERIC (18, 4) DEFAULT ((0)) NOT NULL,
    [wIOUNotCheckout]      NUMERIC (18, 4) DEFAULT ((0)) NOT NULL,
    [wIOUTempStore]        NUMERIC (18, 4) DEFAULT ((0)) NOT NULL,
    [wSubAgentCapitalUsed] NUMERIC (18, 4) DEFAULT ((0)) NOT NULL,
    PRIMARY KEY CLUSTERED ([wAgentCodeIn] ASC)
);














GO



GO



GO



GO



GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'扣減下線股本/月息', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mAgentLineCredit', @level2type = N'COLUMN', @level2name = N'wSubAgentCapitalUsed';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'M + 營運', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mAgentLineCredit', @level2type = N'COLUMN', @level2name = N'wIOUOperate';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'M + 海外', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mAgentLineCredit', @level2type = N'COLUMN', @level2name = N'wIOUForeign';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'M + 海外 + 營運', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mAgentLineCredit', @level2type = N'COLUMN', @level2name = N'wIOUAll';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'M', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mAgentLineCredit', @level2type = N'COLUMN', @level2name = N'wIOU';


GO

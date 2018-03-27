CREATE TABLE [dbo].[mBPlayExchangeMapping] (
    [RowID]                   INT           IDENTITY (1, 1) NOT NULL,
    [wLocation]               VARCHAR (100) NOT NULL,
    [wLineGrp]                NVARCHAR (10) NULL,
    [wTranAcDesc]             NVARCHAR (30) NOT NULL,
    [wTranAgentCode]          VARCHAR (100) NOT NULL,
    [wRecAcDesc]              NVARCHAR (30) NOT NULL,
    [wRecAgentCode]           VARCHAR (100) NOT NULL,
    [wMonth]                  VARCHAR (30)  NOT NULL,
    [wRole]                   VARCHAR (20)  NOT NULL,
    [wType]                   VARCHAR (20)  NOT NULL,
    [wFmTo]                   CHAR (1)      NOT NULL,
    [wCapitalType]            VARCHAR (10)  NOT NULL,
    [wSpecialAgentCode]       VARCHAR (100) NULL,
    [wWinLossCheck]           VARCHAR (3)   NOT NULL,
    [wPlayType]               VARCHAR (10)  NULL,
    [wChipCode]               VARCHAR (50)  NULL,
    [wCurrCode]               VARCHAR (50)  NULL,
    [wSpecialParticipantCode] VARCHAR (100) CONSTRAINT [DF_mBPlayExchangeMapping_wParticipantAgentCode] DEFAULT ('') NULL,
    PRIMARY KEY CLUSTERED ([RowID] ASC)
);






GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'W = 客上 L = 客下', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mBPlayExchangeMapping', @level2type = N'COLUMN', @level2name = N'wWinLossCheck';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'CAPITAL | COMMISSION | FREE_COMM', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mBPlayExchangeMapping', @level2type = N'COLUMN', @level2name = N'wType';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'Special Agent AA840 - 9000013335', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mBPlayExchangeMapping', @level2type = N'COLUMN', @level2name = N'wSpecialAgentCode';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'AGENT | PARTICIPANT | COMP', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mBPlayExchangeMapping', @level2type = N'COLUMN', @level2name = N'wRole';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'單雙月', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mBPlayExchangeMapping', @level2type = N'COLUMN', @level2name = N'wMonth';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'macau,korea,philippines', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mBPlayExchangeMapping', @level2type = N'COLUMN', @level2name = N'wLocation';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'F | T', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mBPlayExchangeMapping', @level2type = N'COLUMN', @level2name = N'wFmTo';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'C = CASH,I = MARKER, CM = 現金M', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mBPlayExchangeMapping', @level2type = N'COLUMN', @level2name = N'wCapitalType';


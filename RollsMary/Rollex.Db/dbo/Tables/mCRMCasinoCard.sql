CREATE TABLE [dbo].[mCRMCasinoCard] (
    [RowID]        BIGINT         NOT NULL,
    [wAgentCodeIn] VARCHAR (14)   NOT NULL,
    [wType]        VARCHAR (10)   NOT NULL,
    [wRefRID]      BIGINT         NOT NULL,
    [wCardTypeRID] BIGINT         NOT NULL,
    [wCardNo]      VARCHAR (30)   NOT NULL,
    [wRemark]      NVARCHAR (100) CONSTRAINT [DF_mCRMCasinoCard_wRemark] DEFAULT (N'') NOT NULL,
    [wStatus]      CHAR (1)       NOT NULL,
    [wLineGrp]     NVARCHAR (10)  NOT NULL,
    [wUpdBy]       BIGINT         NOT NULL,
    [wUpdDt]       DATETIME2 (7)  NOT NULL,
    CONSTRAINT [PK_mCRMCasinoCard] PRIMARY KEY CLUSTERED ([RowID] ASC)
);






GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'A=Active, S=Suspend, E=Expiry', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMCasinoCard', @level2type = N'COLUMN', @level2name = N'wStatus';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'Card Number', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMCasinoCard', @level2type = N'COLUMN', @level2name = N'wCardNo';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'join CRMLookup''s CASINOCARD Type', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMCasinoCard', @level2type = N'COLUMN', @level2name = N'wCardTypeRID';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'mCustomer.RowID / m.Agent.RowID with AUTH', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMCasinoCard', @level2type = N'COLUMN', @level2name = N'wRefRID';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N' CUST= Customer / AUTH=Authorier ', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMCasinoCard', @level2type = N'COLUMN', @level2name = N'wType';


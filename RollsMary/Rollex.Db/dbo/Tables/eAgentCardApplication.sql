CREATE TABLE [dbo].[eAgentCardApplication] (
    [RowID]            BIGINT          NOT NULL,
    [wCompNo]          INT             CONSTRAINT [DF_eAgentCardApplication_wCompNo] DEFAULT ((0)) NOT NULL,
    [wFormNo]          VARCHAR (14)    CONSTRAINT [DF_eAgentCardApplication_wFormNo] DEFAULT ('') NOT NULL,
    [wAgentCodeIn]     VARCHAR (14)    CONSTRAINT [DF_eAgentCardApplication_wAgentCodeIn] DEFAULT ('') NOT NULL,
    [wAgentCode]       NVARCHAR (20)   CONSTRAINT [DF_eAgentCardApplication_wAgentCode] DEFAULT ('') NOT NULL,
    [wAgentCode_Old]   NVARCHAR (20)   CONSTRAINT [DF_eAgentCardApplication_wAgentCode_Old] DEFAULT ('') NOT NULL,
    [wMainCardCodeIn]  VARCHAR (14)    CONSTRAINT [DF_eAgentCardApplication_wMainCardCodeIn] DEFAULT ('') NOT NULL,
    [wCardCodeIn]      VARCHAR (14)    CONSTRAINT [DF_eAgentCardApplication_wCardCodeIn] DEFAULT ('') NOT NULL,
    [wCardNo]          VARCHAR (50)    CONSTRAINT [DF_eAgentCardApplication_wCardNo] DEFAULT ('') NOT NULL,
    [wCName_First]     NVARCHAR (20)   CONSTRAINT [DF_eAgentCardApplication_wCName_First] DEFAULT ('') NOT NULL,
    [wCName_Last]      NVARCHAR (20)   CONSTRAINT [DF_eAgentCardApplication_wCName_Last] DEFAULT ('') NOT NULL,
    [wEName_First]     NVARCHAR (20)   CONSTRAINT [DF_eAgentCardApplication_wEName_First] DEFAULT ('') NOT NULL,
    [wEName_Last]      NVARCHAR (20)   CONSTRAINT [DF_eAgentCardApplication_wEName_Last] DEFAULT ('') NOT NULL,
    [wNameOnCard]      VARCHAR (30)    CONSTRAINT [DF_eAgentCardApplication_wNameOnCard] DEFAULT ('') NOT NULL,
    [wGender]          CHAR (1)        CONSTRAINT [DF_eAgentCardApplication_wGender] DEFAULT ('M') NOT NULL,
    [wBirthDay]        DATE            NOT NULL,
    [wTelCountryCode]  VARCHAR (10)    CONSTRAINT [DF_eAgentCardApplication_wTelCountryCode] DEFAULT ('') NOT NULL,
    [wTelNo]           VARCHAR (20)    CONSTRAINT [DF_eAgentCardApplication_wTelNo] DEFAULT ('') NOT NULL,
    [wCreditAmt]       NUMERIC (22, 2) CONSTRAINT [DF_eAgentCardApplication_wCreditAmt] DEFAULT ((0)) NOT NULL,
    [wCardCollection]  INT             CONSTRAINT [DF_eAgentCardApplication_wCardCollection] DEFAULT ((0)) NOT NULL,
    [wIdNo]            VARCHAR (20)    NOT NULL,
    [wRemark]          NVARCHAR (100)  NOT NULL,
    [wStatus]          CHAR (1)        NOT NULL,
    [wApplicationType] CHAR (1)        CONSTRAINT [DF_eAgentCardApplication_wApplicationType] DEFAULT ('A') NOT NULL,
    [wCurDateTime]     DATETIME2 (7)   CONSTRAINT [DF_eAgentCardApplication_wCurDateTime] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wUpdBy]           BIGINT          NOT NULL,
    [wUpdDt]           DATETIME2 (7)   CONSTRAINT [DF__eAgentCar__wUpdD__70D79AEA] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    CONSTRAINT [PK_eAgentCardApplication] PRIMARY KEY CLUSTERED ([RowID] ASC)
);


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'A = apply new card, C = Change Credit', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eAgentCardApplication', @level2type = N'COLUMN', @level2name = N'wApplicationType';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'I = 申請中, R =被拒絕, A =可使用, S =被冷結, C=被取消', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eAgentCardApplication', @level2type = N'COLUMN', @level2name = N'wStatus';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'Remark', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eAgentCardApplication', @level2type = N'COLUMN', @level2name = N'wRemark';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'ID No.', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eAgentCardApplication', @level2type = N'COLUMN', @level2name = N'wIdNo';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'store where to pickup visa card', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eAgentCardApplication', @level2type = N'COLUMN', @level2name = N'wCardCollection';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'CreditAmt', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eAgentCardApplication', @level2type = N'COLUMN', @level2name = N'wCreditAmt';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'TelNo', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eAgentCardApplication', @level2type = N'COLUMN', @level2name = N'wTelNo';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'TelCountryCode', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eAgentCardApplication', @level2type = N'COLUMN', @level2name = N'wTelCountryCode';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'BirthDay', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eAgentCardApplication', @level2type = N'COLUMN', @level2name = N'wBirthDay';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'Gender', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eAgentCardApplication', @level2type = N'COLUMN', @level2name = N'wGender';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'Eng Last Name', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eAgentCardApplication', @level2type = N'COLUMN', @level2name = N'wEName_Last';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'Eng First Name', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eAgentCardApplication', @level2type = N'COLUMN', @level2name = N'wEName_First';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'Chinese Last Name', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eAgentCardApplication', @level2type = N'COLUMN', @level2name = N'wCName_Last';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'Chinese First Name', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eAgentCardApplication', @level2type = N'COLUMN', @level2name = N'wCName_First';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'visa card no', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eAgentCardApplication', @level2type = N'COLUMN', @level2name = N'wCardNo';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'if main card = maincardcode, else second card no', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eAgentCardApplication', @level2type = N'COLUMN', @level2name = N'wCardCodeIn';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'main card', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eAgentCardApplication', @level2type = N'COLUMN', @level2name = N'wMainCardCodeIn';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'string type form id', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eAgentCardApplication', @level2type = N'COLUMN', @level2name = N'wFormNo';


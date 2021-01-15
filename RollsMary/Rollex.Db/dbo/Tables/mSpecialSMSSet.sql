CREATE TABLE [dbo].[mSpecialSMSSet] (
    [RowID]         BIGINT         IDENTITY (1, 1) NOT NULL,
    [wTemplateType] VARCHAR (50)   CONSTRAINT [DF_mSpecialSMSSet_wTemplateType] DEFAULT ('') NOT NULL,
    [wSMSType]      VARCHAR (50)   CONSTRAINT [DF_mSpecialSMSSet_wSMSType] DEFAULT ('') NOT NULL,
    [wSMSGrp]       VARCHAR (50)   CONSTRAINT [DF_mSpecialSMSSet_wSMSGrp] DEFAULT ('') NOT NULL,
    [wUserType]     VARCHAR (10)   CONSTRAINT [DF_mSpecialSMSSet_wUserType] DEFAULT ('') NOT NULL,
    [wSpName]       VARCHAR (50)   CONSTRAINT [DF_mSpecialSMSSet_wSpName] DEFAULT ('') NOT NULL,
    [wSpParam]      NVARCHAR (500) CONSTRAINT [DF_mSpecialSMSSet_wSpParam] DEFAULT ('') NOT NULL,
    [wStatus]       CHAR (1)       CONSTRAINT [DF_mSpecialSMSSet_wStatus] DEFAULT ('A') NOT NULL,
    [wSeq]          INT            CONSTRAINT [DF_mSpecialSMSSet_wSeq] DEFAULT ((0)) NOT NULL,
    [wDesc]         NVARCHAR (50)  CONSTRAINT [DF_mSpecialSMSSet_wDesc] DEFAULT ('') NOT NULL,
    CONSTRAINT [PK__mSpecialSMSSet] PRIMARY KEY CLUSTERED ([RowID] ASC)
);




GO



GO



GO



GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'sp param', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mSpecialSMSSet', @level2type = N'COLUMN', @level2name = N'wSpParam';




GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'stored procedures', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mSpecialSMSSet', @level2type = N'COLUMN', @level2name = N'wSpName';




GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'template type in mSMSLexl1', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mSpecialSMSSet', @level2type = N'COLUMN', @level2name = N'wTemplateType';




GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'type in mUsrSMSGroup', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mSpecialSMSSet', @level2type = N'COLUMN', @level2name = N'wUserType';




GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'sms group', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mSpecialSMSSet', @level2type = N'COLUMN', @level2name = N'wSMSGrp';




GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'sms type', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mSpecialSMSSet', @level2type = N'COLUMN', @level2name = N'wSMSType';




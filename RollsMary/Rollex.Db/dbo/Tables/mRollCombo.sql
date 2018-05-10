CREATE TABLE [dbo].[mRollCombo] (
    [wLocationGrp]     VARCHAR (15)   NOT NULL,
    [wPlayType]        VARCHAR (10)   NOT NULL,
    [wChipCode]        VARCHAR (10)   NOT NULL,
    [wCurrCode]        VARCHAR (3)    NOT NULL,
    [wShowType]        VARCHAR (3)    CONSTRAINT [DF__mRollComb__wShow__1705CEC5] DEFAULT ('') NOT NULL,
    [wCounterChipCode] VARCHAR (10)   CONSTRAINT [DF__mRollComb__wCoun__19C30B36] DEFAULT ('') NOT NULL,
    [wIOUCurrCode]     VARCHAR (10)   CONSTRAINT [DF_mRollCombo_wIOUCurrCode] DEFAULT ('') NOT NULL,
    [wRollComboCName]  NVARCHAR (50)  CONSTRAINT [DF_mRollCombo_wCName] DEFAULT ('') NOT NULL,
    [wRollComboEName]  NVARCHAR (100) CONSTRAINT [DF_mRollCombo_wEName] DEFAULT ('') NOT NULL,
    [wRollCombo]       VARCHAR (20)   CONSTRAINT [DF_mRollCombo_wRollCombo] DEFAULT ('') NOT NULL,
    [wCompNoAvailable] VARCHAR (100)  CONSTRAINT [DF__mRollComb__wComp__71F5DC55] DEFAULT ('') NOT NULL,
    CONSTRAINT [PK_mRollCombo] PRIMARY KEY CLUSTERED ([wLocationGrp] ASC, [wPlayType] ASC, [wChipCode] ASC, [wCurrCode] ASC, [wShowType] ASC)
);












GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'empty = all ', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mRollCombo', @level2type = N'COLUMN', @level2name = N'wCompNoAvailable';


CREATE TABLE [dbo].[mRollCombo]
(
[wLocationGrp] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wPlayType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wChipCode] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wShowType] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mRollComb__wShow__1705CEC5] DEFAULT (''),
[wCounterChipCode] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mRollComb__wCoun__19C30B36] DEFAULT (''),
[wIOUCurrCode] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mRollCombo_wIOUCurrCode] DEFAULT (''),
[wRollComboCName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mRollCombo_wCName] DEFAULT (''),
[wRollComboEName] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mRollCombo_wEName] DEFAULT (''),
[wRollCombo] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mRollCombo_wRollCombo] DEFAULT (''),
[wCompNoAvailable] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mRollComb__wComp__71F5DC55] DEFAULT (''),
[wSettleCurrCode] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mRollCombo_wSettleCurrCode] DEFAULT ('')
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[mRollCombo] ADD CONSTRAINT [PK_mRollCombo] PRIMARY KEY CLUSTERED  ([wLocationGrp], [wPlayType], [wChipCode], [wCurrCode], [wShowType]) ON [PRIMARY]
GO
EXEC sp_addextendedproperty N'MS_Description', N'empty = all ', 'SCHEMA', N'dbo', 'TABLE', N'mRollCombo', 'COLUMN', N'wCompNoAvailable'
GO

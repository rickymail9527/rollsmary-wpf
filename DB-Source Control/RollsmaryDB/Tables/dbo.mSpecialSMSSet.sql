CREATE TABLE [dbo].[mSpecialSMSSet]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wTemplateType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mSpecialSMSSet_wTemplateType] DEFAULT (''),
[wSMSType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mSpecialSMSSet_wSMSType] DEFAULT (''),
[wSMSGrp] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mSpecialSMSSet_wSMSGrp] DEFAULT (''),
[wUserType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mSpecialSMSSet_wUserType] DEFAULT (''),
[wSpName] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mSpecialSMSSet_wSpName] DEFAULT (''),
[wSpParam] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mSpecialSMSSet_wSpParam] DEFAULT (''),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mSpecialSMSSet_wStatus] DEFAULT ('A'),
[wSeq] [int] NOT NULL CONSTRAINT [DF_mSpecialSMSSet_wSeq] DEFAULT ((0)),
[wDesc] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mSpecialSMSSet_wDesc] DEFAULT ('')
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[mSpecialSMSSet] ADD CONSTRAINT [PK__mSpecialSMSSet] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
EXEC sp_addextendedproperty N'MS_Description', N'sms group', 'SCHEMA', N'dbo', 'TABLE', N'mSpecialSMSSet', 'COLUMN', N'wSMSGrp'
GO
EXEC sp_addextendedproperty N'MS_Description', N'sms type', 'SCHEMA', N'dbo', 'TABLE', N'mSpecialSMSSet', 'COLUMN', N'wSMSType'
GO
EXEC sp_addextendedproperty N'MS_Description', N'stored procedures', 'SCHEMA', N'dbo', 'TABLE', N'mSpecialSMSSet', 'COLUMN', N'wSpName'
GO
EXEC sp_addextendedproperty N'MS_Description', N'sp param', 'SCHEMA', N'dbo', 'TABLE', N'mSpecialSMSSet', 'COLUMN', N'wSpParam'
GO
EXEC sp_addextendedproperty N'MS_Description', N'template type in mSMSLexl1', 'SCHEMA', N'dbo', 'TABLE', N'mSpecialSMSSet', 'COLUMN', N'wTemplateType'
GO
EXEC sp_addextendedproperty N'MS_Description', N'type in mUsrSMSGroup', 'SCHEMA', N'dbo', 'TABLE', N'mSpecialSMSSet', 'COLUMN', N'wUserType'
GO

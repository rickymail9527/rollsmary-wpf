CREATE TABLE [dbo].[eAgentCardApplication]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL CONSTRAINT [DF_eAgentCardApplication_wCompNo] DEFAULT ((0)),
[wFormNo] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentCardApplication_wFormNo] DEFAULT (''),
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentCardApplication_wAgentCodeIn] DEFAULT (''),
[wAgentCode] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentCardApplication_wAgentCode] DEFAULT (''),
[wAgentCode_Old] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentCardApplication_wAgentCode_Old] DEFAULT (''),
[wMainCardCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentCardApplication_wMainCardCodeIn] DEFAULT (''),
[wCardCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentCardApplication_wCardCodeIn] DEFAULT (''),
[wCardNo] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentCardApplication_wCardNo] DEFAULT (''),
[wCName_First] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentCardApplication_wCName_First] DEFAULT (''),
[wCName_Last] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentCardApplication_wCName_Last] DEFAULT (''),
[wEName_First] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentCardApplication_wEName_First] DEFAULT (''),
[wEName_Last] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentCardApplication_wEName_Last] DEFAULT (''),
[wNameOnCard] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentCardApplication_wNameOnCard] DEFAULT (''),
[wGender] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentCardApplication_wGender] DEFAULT ('M'),
[wBirthDay] [date] NOT NULL,
[wTelCountryCode] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentCardApplication_wTelCountryCode] DEFAULT (''),
[wTelNo] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentCardApplication_wTelNo] DEFAULT (''),
[wCreditAmt] [numeric] (22, 2) NOT NULL CONSTRAINT [DF_eAgentCardApplication_wCreditAmt] DEFAULT ((0)),
[wCardCollection] [int] NOT NULL CONSTRAINT [DF_eAgentCardApplication_wCardCollection] DEFAULT ((0)),
[wIdNo] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRemark] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wApplicationType] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentCardApplication_wApplicationType] DEFAULT ('A'),
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF_eAgentCardApplication_wCurDateTime] DEFAULT ([dbo].[fnUTC8Now]()),
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__eAgentCar__wUpdD__70D79AEA] DEFAULT ([dbo].[fnUTC8Now]())
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[eAgentCardApplication] ADD CONSTRAINT [PK_eAgentCardApplication] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
EXEC sp_addextendedproperty N'MS_Description', N'A = apply new card, C = Change Credit', 'SCHEMA', N'dbo', 'TABLE', N'eAgentCardApplication', 'COLUMN', N'wApplicationType'
GO
EXEC sp_addextendedproperty N'MS_Description', N'BirthDay', 'SCHEMA', N'dbo', 'TABLE', N'eAgentCardApplication', 'COLUMN', N'wBirthDay'
GO
EXEC sp_addextendedproperty N'MS_Description', N'if main card = maincardcode, else second card no', 'SCHEMA', N'dbo', 'TABLE', N'eAgentCardApplication', 'COLUMN', N'wCardCodeIn'
GO
EXEC sp_addextendedproperty N'MS_Description', N'store where to pickup visa card', 'SCHEMA', N'dbo', 'TABLE', N'eAgentCardApplication', 'COLUMN', N'wCardCollection'
GO
EXEC sp_addextendedproperty N'MS_Description', N'visa card no', 'SCHEMA', N'dbo', 'TABLE', N'eAgentCardApplication', 'COLUMN', N'wCardNo'
GO
EXEC sp_addextendedproperty N'MS_Description', N'Chinese First Name', 'SCHEMA', N'dbo', 'TABLE', N'eAgentCardApplication', 'COLUMN', N'wCName_First'
GO
EXEC sp_addextendedproperty N'MS_Description', N'Chinese Last Name', 'SCHEMA', N'dbo', 'TABLE', N'eAgentCardApplication', 'COLUMN', N'wCName_Last'
GO
EXEC sp_addextendedproperty N'MS_Description', N'CreditAmt', 'SCHEMA', N'dbo', 'TABLE', N'eAgentCardApplication', 'COLUMN', N'wCreditAmt'
GO
EXEC sp_addextendedproperty N'MS_Description', N'Eng First Name', 'SCHEMA', N'dbo', 'TABLE', N'eAgentCardApplication', 'COLUMN', N'wEName_First'
GO
EXEC sp_addextendedproperty N'MS_Description', N'Eng Last Name', 'SCHEMA', N'dbo', 'TABLE', N'eAgentCardApplication', 'COLUMN', N'wEName_Last'
GO
EXEC sp_addextendedproperty N'MS_Description', N'string type form id', 'SCHEMA', N'dbo', 'TABLE', N'eAgentCardApplication', 'COLUMN', N'wFormNo'
GO
EXEC sp_addextendedproperty N'MS_Description', N'Gender', 'SCHEMA', N'dbo', 'TABLE', N'eAgentCardApplication', 'COLUMN', N'wGender'
GO
EXEC sp_addextendedproperty N'MS_Description', N'ID No.', 'SCHEMA', N'dbo', 'TABLE', N'eAgentCardApplication', 'COLUMN', N'wIdNo'
GO
EXEC sp_addextendedproperty N'MS_Description', N'main card', 'SCHEMA', N'dbo', 'TABLE', N'eAgentCardApplication', 'COLUMN', N'wMainCardCodeIn'
GO
EXEC sp_addextendedproperty N'MS_Description', N'Remark', 'SCHEMA', N'dbo', 'TABLE', N'eAgentCardApplication', 'COLUMN', N'wRemark'
GO
EXEC sp_addextendedproperty N'MS_Description', N'I = 申請中, R =被拒絕, A =可使用, S =被冷結, C=被取消', 'SCHEMA', N'dbo', 'TABLE', N'eAgentCardApplication', 'COLUMN', N'wStatus'
GO
EXEC sp_addextendedproperty N'MS_Description', N'TelCountryCode', 'SCHEMA', N'dbo', 'TABLE', N'eAgentCardApplication', 'COLUMN', N'wTelCountryCode'
GO
EXEC sp_addextendedproperty N'MS_Description', N'TelNo', 'SCHEMA', N'dbo', 'TABLE', N'eAgentCardApplication', 'COLUMN', N'wTelNo'
GO

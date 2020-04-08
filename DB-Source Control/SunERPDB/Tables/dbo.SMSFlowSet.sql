CREATE TABLE [dbo].[SMSFlowSet]
(
[RowID] [bigint] NOT NULL,
[SMSType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_SMSFlowSet_SMSType] DEFAULT (''),
[TemplateType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_SMSFlowSet_TemplateType] DEFAULT (''),
[FlowType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[FollowTeamStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[FollowUsrStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[LineGrp] [nvarchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[DeptCode] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RecipientType] [int] NOT NULL,
[FollowIsMain] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_SMSFlowSet_FollowIsMain] DEFAULT ('N'),
[Sender] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_SMSFlowSet_Sender] DEFAULT ('')
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[SMSFlowSet] ADD CONSTRAINT [PK__SMSFlowS__FFEE74511241C2BE] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
EXEC sp_addextendedproperty N'MS_Description', N'This is SMSType at SMSDataModel, NOT SmsEbolaTemplateType nor SmsDisplayType', 'SCHEMA', N'dbo', 'TABLE', N'SMSFlowSet', 'COLUMN', N'SMSType'
GO
EXEC sp_addextendedproperty N'MS_Description', N'', 'SCHEMA', N'dbo', 'TABLE', N'SMSFlowSet', 'COLUMN', N'TemplateType'
GO

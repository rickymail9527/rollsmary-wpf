CREATE TABLE [dbo].[UsrSMSGroupSet]
(
[RowID] [bigint] NOT NULL,
[SMSGrp] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[CustomerRID] [bigint] NULL,
[OutputType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[UsrSMSGroupSet] ADD CONSTRAINT [PK__UsrSMSGroupSet] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
EXEC sp_addextendedproperty N'MS_Description', N'SMS | UO | SC', 'SCHEMA', N'dbo', 'TABLE', N'UsrSMSGroupSet', 'COLUMN', N'OutputType'
GO

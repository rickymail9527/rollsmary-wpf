CREATE TABLE [dbo].[eUsrSMSTel]
(
[RowID] [bigint] NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCustomerRid] [bigint] NULL,
[wType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wUserLineGrp] [nvarchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wDialCode] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wTel] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSMSGrp] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wManageLvlAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSeq] [int] NOT NULL CONSTRAINT [DF_eUsrSMSTel_wSeq] DEFAULT ((0)),
[wCountryCode] [char] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[eUsrSMSTel] ADD CONSTRAINT [PK__eUsrSMST__FFEE7451160D4585] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [PI_eUsrSMSTel01] ON [dbo].[eUsrSMSTel] ([wAgentCodeIn]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [PI_eUsrSMSTel02] ON [dbo].[eUsrSMSTel] ([wCustomerRid]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [PI_eUsrSMSTel03] ON [dbo].[eUsrSMSTel] ([wType]) INCLUDE ([wDialCode], [wSMSGrp], [wTel]) ON [PRIMARY]
GO
EXEC sp_addextendedproperty N'MS_Description', N'AGENT | 
USER | 
MANAGE', 'SCHEMA', N'dbo', 'TABLE', N'eUsrSMSTel', 'COLUMN', N'wType'
GO

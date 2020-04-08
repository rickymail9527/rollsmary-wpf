CREATE TABLE [dbo].[mAgentContactMethod]
(
[RowID] [bigint] NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wPriority] [int] NOT NULL CONSTRAINT [DF_mAgentContact_wPriority] DEFAULT ((5)),
[wType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wValue] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRemark] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentContact_wRemark] DEFAULT (N''),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentContact_wStatus] DEFAULT ('A'),
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[mAgentContactMethod] ADD CONSTRAINT [PK_mAgentContact] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [PI_mAgentContactMethod01] ON [dbo].[mAgentContactMethod] ([wAgentCodeIn], [wStatus]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'CRM收到會藉部要求, 要記低戶口其他聯繫方法的優先次序', 'SCHEMA', N'dbo', 'TABLE', N'mAgentContactMethod', NULL, NULL
GO
EXEC sp_addextendedproperty N'MS_Description', N'重要性', 'SCHEMA', N'dbo', 'TABLE', N'mAgentContactMethod', 'COLUMN', N'wPriority'
GO
EXEC sp_addextendedproperty N'MS_Description', N'聯繫類型, mLookup = ''AgentContactType'', eg: WECHAT/LINE/WHATSAPP', 'SCHEMA', N'dbo', 'TABLE', N'mAgentContactMethod', 'COLUMN', N'wType'
GO
EXEC sp_addextendedproperty N'MS_Description', N'此類型的 ID, 例如 WechatID, LineID, whatsapp 的電話', 'SCHEMA', N'dbo', 'TABLE', N'mAgentContactMethod', 'COLUMN', N'wValue'
GO

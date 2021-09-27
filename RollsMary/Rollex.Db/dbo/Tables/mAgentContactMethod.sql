CREATE TABLE [dbo].[mAgentContactMethod] (
    [RowID]        BIGINT         NOT NULL,
    [wAgentCodeIn] VARCHAR (14)   NOT NULL,
    [wPriority]    INT            CONSTRAINT [DF_mAgentContact_wPriority] DEFAULT ((5)) NOT NULL,
    [wType]        VARCHAR (30)   NOT NULL,
    [wValue]       NVARCHAR (50)  NOT NULL,
    [wRemark]      NVARCHAR (100) CONSTRAINT [DF_mAgentContact_wRemark] DEFAULT (N'') NOT NULL,
    [wStatus]      CHAR (1)       CONSTRAINT [DF_mAgentContact_wStatus] DEFAULT ('A') NOT NULL,
    [wCrtDt]       DATETIME2 (7)  NOT NULL,
    [wCrtBy]       BIGINT         NOT NULL,
    [wUpdDt]       DATETIME2 (7)  NOT NULL,
    [wUpdBy]       BIGINT         NOT NULL,
    CONSTRAINT [PK_mAgentContact] PRIMARY KEY CLUSTERED ([RowID] ASC) ON [PRIMARY]
);


GO
CREATE NONCLUSTERED INDEX [PI_mAgentContactMethod01]
    ON [dbo].[mAgentContactMethod]([wAgentCodeIn] ASC, [wStatus] ASC)
    ON [PRIMARY];


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'此類型的 ID, 例如 WechatID, LineID, whatsapp 的電話', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mAgentContactMethod', @level2type = N'COLUMN', @level2name = N'wValue';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'聯繫類型, mLookup = ''AgentContactType'', eg: WECHAT/LINE/WHATSAPP', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mAgentContactMethod', @level2type = N'COLUMN', @level2name = N'wType';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'重要性', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mAgentContactMethod', @level2type = N'COLUMN', @level2name = N'wPriority';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'CRM收到會藉部要求, 要記低戶口其他聯繫方法的優先次序', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mAgentContactMethod';


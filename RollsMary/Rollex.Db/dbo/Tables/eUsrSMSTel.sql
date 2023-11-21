CREATE TABLE [dbo].[eUsrSMSTel] (
    [RowID]                 BIGINT        NOT NULL,
    [wAgentCodeIn]          VARCHAR (14)  NULL,
    [wCustomerRid]          BIGINT        NULL,
    [wType]                 VARCHAR (10)  NOT NULL,
    [wUserLineGrp]          NVARCHAR (10) NULL,
    [wDialCode]             VARCHAR (5)   NULL,
    [wTel]                  VARCHAR (20)  NOT NULL,
    [wSMSGrp]               VARCHAR (50)  NOT NULL,
    [wManageLvlAgentCodeIn] VARCHAR (14)  NULL,
    [wSeq]                  INT           CONSTRAINT [DF_eUsrSMSTel_wSeq] DEFAULT ((0)) NOT NULL,
    PRIMARY KEY CLUSTERED ([RowID] ASC)
);




















GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'AGENT | 
USER | 
MANAGE', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eUsrSMSTel', @level2type = N'COLUMN', @level2name = N'wType';


GO



GO



GO
CREATE NONCLUSTERED INDEX [PI_eUsrSMSTel03]
    ON [dbo].[eUsrSMSTel]([wType] ASC)
    INCLUDE([wDialCode], [wSMSGrp], [wTel]);


GO
CREATE NONCLUSTERED INDEX [PI_eUsrSMSTel02]
    ON [dbo].[eUsrSMSTel]([wCustomerRid] ASC);


GO
CREATE NONCLUSTERED INDEX [PI_eUsrSMSTel01]
    ON [dbo].[eUsrSMSTel]([wAgentCodeIn] ASC);


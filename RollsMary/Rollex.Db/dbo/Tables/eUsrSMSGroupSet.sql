CREATE TABLE [dbo].[eUsrSMSGroupSet] (
    [RowID]        BIGINT       NOT NULL,
    [wSMSGrp]      VARCHAR (50) NOT NULL,
    [wAgentCodeIn] VARCHAR (14) NULL,
    [wCustomerRid] BIGINT       NULL,
    [wOutputType]  VARCHAR (10) NOT NULL,
    [wStatus]      CHAR (1)     NOT NULL,
    CONSTRAINT [PK__eUsrSMSG__FFEE745187DB7A44] PRIMARY KEY CLUSTERED ([RowID] ASC)
);
















GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'SMS | UO | SC', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eUsrSMSGroupSet', @level2type = N'COLUMN', @level2name = N'wOutputType';


GO



GO



GO
CREATE NONCLUSTERED INDEX [PI_eUsrSMSGroupSet03]
    ON [dbo].[eUsrSMSGroupSet]([wOutputType] ASC)
    INCLUDE([wSMSGrp], [wStatus]);


GO
CREATE NONCLUSTERED INDEX [PI_eUsrSMSGroupSet02]
    ON [dbo].[eUsrSMSGroupSet]([wCustomerRid] ASC);


GO
CREATE NONCLUSTERED INDEX [PI_eUsrSMSGroupSet01]
    ON [dbo].[eUsrSMSGroupSet]([wAgentCodeIn] ASC);


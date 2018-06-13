CREATE TABLE [dbo].[mCustExternal] (
    [wCustomerRid] BIGINT        NOT NULL,
    [wCompType]    VARCHAR (20)  NOT NULL,
    [wCustomerID]  VARCHAR (50)  NOT NULL,
    [wUpdBy]       BIGINT        NOT NULL,
    [wUpdDt]       DATETIME2 (7) NOT NULL,
    CONSTRAINT [PK_mCustExternal] PRIMARY KEY CLUSTERED ([wCustomerRid] ASC)
);


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'Third party customer unique key', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCustExternal', @level2type = N'COLUMN', @level2name = N'wCustomerID';


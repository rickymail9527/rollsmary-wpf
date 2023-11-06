CREATE TABLE [dbo].[mCRMTransport] (
    [RowID]      BIGINT          NOT NULL,
    [wType]      VARCHAR (15)    NOT NULL,
    [wRefRID]    BIGINT          NOT NULL,
    [wOptionRID] BIGINT          NOT NULL,
    [wOption]    VARCHAR (10)    NOT NULL,
    [wCurrCode]  VARCHAR (3)     NOT NULL,
    [wValue]     NUMERIC (18, 4) NOT NULL,
    [wStatus]    CHAR (1)        NOT NULL,
    [wLineGrp]   NVARCHAR (10)   NOT NULL,
    [wUpdBy]     BIGINT          NOT NULL,
    [wUpdDt]     DATETIME2 (7)   NOT NULL,
    CONSTRAINT [PK_mCRMTransport] PRIMARY KEY CLUSTERED ([RowID] ASC)
);




GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'A=Active, T=Teminate', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMTransport', @level2type = N'COLUMN', @level2name = N'wStatus';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'Currency Code', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMTransport', @level2type = N'COLUMN', @level2name = N'wCurrCode';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'不同類型(e.g.: if wType=''SHIP_ROUTE'' then S=Single Trip/ R=Round Trip)', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMTransport', @level2type = N'COLUMN', @level2name = N'wOption';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'另外相關資料LINK RowID', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMTransport', @level2type = N'COLUMN', @level2name = N'wOptionRID';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'相關資料LINK RID', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMTransport', @level2type = N'COLUMN', @level2name = N'wRefRID';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'SHIP_ROUTE=船航線, SHIP_TICKPRICE=船票航線票價', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMTransport', @level2type = N'COLUMN', @level2name = N'wType';


CREATE TABLE [dbo].[zCombineDuplicateCustomerLog] (
    [wTableRowID] BIGINT        NOT NULL,
    [wTableName]  VARCHAR (50)  NOT NULL,
    [wFmCustRID]  BIGINT        NOT NULL,
    [wToCustRID]  BIGINT        NOT NULL,
    [wUpdDt]      DATETIME2 (7) NOT NULL
);


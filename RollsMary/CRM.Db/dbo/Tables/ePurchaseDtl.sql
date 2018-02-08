CREATE TABLE [dbo].[ePurchaseDtl] (
    [RowID]        BIGINT          NOT NULL,
    [wPurchaseRid] BIGINT          NOT NULL,
    [wCurrCode]    VARCHAR (3)     NOT NULL,
    [wCurrRate]    NUMERIC (12, 6) NOT NULL,
    [wUnitCost]    NUMERIC (18, 4) NOT NULL,
    [wQty]         INT             NOT NULL,
    [wItemRid]     BIGINT          NOT NULL,
    [wStatus]      CHAR (1)        CONSTRAINT [DF_ePurchaseDtl_wStatus] DEFAULT ('A') NOT NULL,
    [wCrtDt]       DATETIME2 (7)   NOT NULL,
    [wCrtBy]       BIGINT          NOT NULL,
    [wUpdDt]       DATETIME2 (7)   NOT NULL,
    [wUpdBy]       BIGINT          NOT NULL,
    [wStockInQty]  INT             CONSTRAINT [DF_ePurchaseDtl_wStockInQty] DEFAULT ((0)) NOT NULL,
    [wValidDate]   DATETIME2 (7)   NULL,
    CONSTRAINT [PK_ePurchaseDtl] PRIMARY KEY CLUSTERED ([RowID] ASC)
);










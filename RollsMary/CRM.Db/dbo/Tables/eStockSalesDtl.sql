CREATE TABLE [dbo].[eStockSalesDtl] (
    [RowID]          BIGINT          NOT NULL,
    [wStockSalesRid] BIGINT          NOT NULL,
    [wItemRid]       BIGINT          NOT NULL,
    [wTotalCostHKD]  NUMERIC (18, 4) NOT NULL,
    [wTotalPriceHKD] NUMERIC (18, 4) NOT NULL,
    [wQty]           INT             NOT NULL,
    [wStatus]        CHAR (1)        CONSTRAINT [DF_eStockSalesDtl_wStatus] DEFAULT ('A') NOT NULL,
    [wCrtDt]         DATETIME2 (7)   NOT NULL,
    [wCrtBy]         BIGINT          NOT NULL,
    [wUpdDt]         DATETIME2 (7)   NOT NULL,
    [wUpdBy]         BIGINT          NOT NULL,
    [wUnitPriceHKD]  NUMERIC (18, 4) NOT NULL,
    CONSTRAINT [PK_eStockSalesDtl] PRIMARY KEY CLUSTERED ([RowID] ASC)
);




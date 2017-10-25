CREATE TABLE [dbo].[eStockSales] (
    [RowID]                 BIGINT          NOT NULL,
    [wOutWarehouseRid]      BIGINT          NOT NULL,
    [wRefNo]                VARCHAR (50)    NOT NULL,
    [wPaymentMethod]        VARCHAR (30)    NOT NULL,
    [wSalesDt]              DATETIME2 (7)   NOT NULL,
    [wSalesDeptCd]          VARCHAR (30)    NOT NULL,
    [wSalesmanRid]          BIGINT          NOT NULL,
    [wDebitAgentCodeIn]     VARCHAR (14)    NOT NULL,
    [wRecipientAgentCodeIn] VARCHAR (14)    NOT NULL,
    [wSalesTotalPrice]      NUMERIC (18, 4) NOT NULL,
    [wSalesStatus]          VARCHAR (30)    NOT NULL,
    [wStatus]               CHAR (1)        CONSTRAINT [DF_eStockSales_wStatus] DEFAULT ('A') NOT NULL,
    [wCrtDt]                DATETIME2 (7)   NOT NULL,
    [wCrtBy]                BIGINT          NOT NULL,
    [wUpdDt]                DATETIME2 (7)   NOT NULL,
    [wUpdBy]                BIGINT          NOT NULL,
    [wGiftReasonCd]         VARCHAR (30)    CONSTRAINT [DF_eStockSales_wGiftReasonCd] DEFAULT ('') NOT NULL,
    CONSTRAINT [PK_eStockSales] PRIMARY KEY CLUSTERED ([RowID] ASC)
);






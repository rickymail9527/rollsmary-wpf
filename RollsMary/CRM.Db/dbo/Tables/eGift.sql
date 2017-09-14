CREATE TABLE [dbo].[eGift] (
    [RowID]             BIGINT          NOT NULL,
    [wCompNo]           INT             NOT NULL,
    [wCageCodeIn]       VARCHAR (14)    NOT NULL,
    [wDeptCd]           VARCHAR (30)    NOT NULL,
    [wStaffRid]         BIGINT          NOT NULL,
    [wAgentCodeIn]      VARCHAR (14)    NOT NULL,
    [wDate]             DATE            NOT NULL,
    [wRecipient]        NVARCHAR (50)   NOT NULL,
    [wCurrCode]         VARCHAR (6)     NOT NULL,
    [wAmount]           NUMERIC (18, 4) NOT NULL,
    [wType]             VARCHAR (30)    NOT NULL,
    [wSubType]          VARCHAR (30)    NOT NULL,
    [wRemark]           NVARCHAR (500)  NOT NULL,
    [wRefBookingRid]    BIGINT          CONSTRAINT [DF_eGift_wRefBookingRid] DEFAULT ((-1)) NOT NULL,
    [wRefStockSalesRid] BIGINT          CONSTRAINT [DF_eGift_wRefStockSalesDtlRid] DEFAULT ((-1)) NOT NULL,
    [wStatus]           CHAR (1)        CONSTRAINT [DF_eGift_wStatus] DEFAULT ('A') NOT NULL,
    [wCrtDt]            DATETIME2 (7)   NOT NULL,
    [wCrtBy]            BIGINT          NOT NULL,
    [wUpdDt]            DATETIME2 (7)   NOT NULL,
    [wUpdBy]            BIGINT          NOT NULL,
    CONSTRAINT [PK_eGift] PRIMARY KEY CLUSTERED ([RowID] ASC)
);




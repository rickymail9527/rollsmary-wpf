CREATE TABLE [dbo].[eAgentCardCashTran] (
    [RowID]        BIGINT          NOT NULL,
    [wCompNo]      INT             NOT NULL,
    [wCageCodeIn]  VARCHAR (14)    NOT NULL,
    [wCardCodeIn]  VARCHAR (14)    NOT NULL,
    [wCurDateTime] DATETIME2 (7)   NOT NULL,
    [wCashInAmt]   NUMERIC (18, 6) DEFAULT ((0)) NOT NULL,
    [wBal]         NUMERIC (18, 6) DEFAULT ((0)) NOT NULL,
    [wRemark]      NVARCHAR (100)  NULL,
    [wTxNo]        VARCHAR (20)    NULL,
    [wUpdBy]       BIGINT          DEFAULT ((0)) NOT NULL,
    [wUpdDt]       DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    PRIMARY KEY CLUSTERED ([RowID] ASC) WITH (DATA_COMPRESSION = PAGE)
);












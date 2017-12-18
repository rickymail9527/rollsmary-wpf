CREATE TABLE [dbo].[eCashTransfer] (
    [RowID]                BIGINT          NOT NULL,
    [wRefNo]               VARCHAR (30)    NOT NULL,
    [wInCounterRid]        BIGINT          NOT NULL,
    [wInAgentCodeIn]       VARCHAR (14)    NOT NULL,
    [wOutAgentCodeIn]      VARCHAR (14)    NOT NULL,
    [wIsAuthorized]        CHAR (1)        CONSTRAINT [DF_eCashTransfer_wIsAuthorizedTransfer] DEFAULT ('N') NOT NULL,
    [wCurrCd]              VARCHAR (30)    NOT NULL,
    [wCurrRate]            NUMERIC (18, 4) NOT NULL,
    [wAmount]              NUMERIC (18, 4) CONSTRAINT [DF_eCashTransfer_wAmount] DEFAULT ((0)) NOT NULL,
    [wRemark]              NVARCHAR (500)  NOT NULL,
    [wStatus]              CHAR (1)        CONSTRAINT [DF_eCashTransfer_wStatus] DEFAULT ('A') NOT NULL,
    [wCashTransferStatus]  VARCHAR (5)     NOT NULL,
    [wTransferGUID]        VARCHAR (30)    NOT NULL,
    [wRelatedBookingRefNo] VARCHAR (500)   NOT NULL,
    [wCrtBy]               BIGINT          NOT NULL,
    [wCrtDt]               DATETIME2 (7)   NOT NULL,
    [wUpdBy]               BIGINT          NOT NULL,
    [wUpdDt]               DATETIME2 (7)   NOT NULL,
    CONSTRAINT [PK_eCashTransfer] PRIMARY KEY CLUSTERED ([RowID] ASC)
);








CREATE TABLE [dbo].[eAgentCardCreditTran] (
    [RowID]       BIGINT          NOT NULL,
    [wCardCodeIn] VARCHAR (14)    NULL,
    [wYear]       VARCHAR (4)     NULL,
    [wMonth]      VARCHAR (2)     NULL,
    [wCreditAmt]  NUMERIC (18, 4) CONSTRAINT [DF__eAgentCar__wCred__351F763A] DEFAULT ((0)) NULL,
    [wUpdBy]      BIGINT          NULL,
    [wUpdDt]      DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    CONSTRAINT [PK__eAgentCardCreditTran] PRIMARY KEY CLUSTERED ([RowID] ASC) WITH (DATA_COMPRESSION = PAGE)
);














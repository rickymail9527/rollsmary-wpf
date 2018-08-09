CREATE TABLE [dbo].[GlBalTran] (
    [RowID]       BIGINT          IDENTITY (1, 1) NOT NULL,
    [wYear]       VARCHAR (4)     NOT NULL,
    [wMonth]      VARCHAR (2)     NOT NULL,
    [wCompNo]     INT             NULL,
    [wDeptCode]   VARCHAR (25)    NOT NULL,
    [wAcctCode]   VARCHAR (25)    NOT NULL,
    [wShare]      TINYINT         NULL,
    [wVouId]      INT             NOT NULL,
    [wBalType]    CHAR (1)        NULL,
    [wVouAmt]     DECIMAL (18, 6) NULL,
    [wCurrCode]   VARCHAR (5)     NOT NULL,
    [wCurrRate]   DECIMAL (18, 6) NULL,
    [wVouAmtMain] DECIMAL (18, 6) NULL,
    [wBalSign]    TINYINT         NULL,
    [wUpdBy]      BIGINT          NOT NULL,
    [wUpdDt]      DATETIME        NOT NULL,
    CONSTRAINT [PK_GlBalTran] PRIMARY KEY CLUSTERED ([RowID] ASC)
);


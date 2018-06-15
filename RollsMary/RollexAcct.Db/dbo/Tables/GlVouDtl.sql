CREATE TABLE [dbo].[GlVouDtl] (
    [RowID]       BIGINT          IDENTITY (1, 1) NOT NULL,
    [wVouId]      INT             NOT NULL,
    [wCompNo]     INT             NULL,
    [wDeptCode]   VARCHAR (25)    NULL,
    [wAcctCode]   VARCHAR (25)    NULL,
    [wShare]      TINYINT         NULL,
    [wRefNo]      NVARCHAR (25)   NULL,
    [wVouDesc]    NVARCHAR (50)   NULL,
    [wBalType]    CHAR (1)        NULL,
    [wVouAmt]     DECIMAL (18, 6) NULL,
    [wCurrCode]   VARCHAR (5)     NOT NULL,
    [wCurrRate]   DECIMAL (18, 6) NULL,
    [wVouAmtMain] DECIMAL (18, 6) NULL,
    [wUpdBy]      BIGINT          NOT NULL,
    [wUpdDt]      DATETIME        NOT NULL,
    [wIsAutoGen]  VARCHAR (1)     NULL,
    [wVouDtlId]   INT             NOT NULL,
    [wEventCode]  NVARCHAR (50)   NULL,
    CONSTRAINT [PK__GlVouDtl__FFEE7451108B795B] PRIMARY KEY CLUSTERED ([RowID] ASC) WITH (FILLFACTOR = 90)
);


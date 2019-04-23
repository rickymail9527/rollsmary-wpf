CREATE TABLE [dbo].[FxRate] (
    [RowID]           INT             IDENTITY (1, 1) NOT NULL,
    [wYear]           VARCHAR (4)     NOT NULL,
    [wMonth]          VARCHAR (2)     NOT NULL,
    [wCurrCode]       VARCHAR (5)     NOT NULL,
    [wCurrRate]       DECIMAL (18, 6) NOT NULL,
    [wUpdBy]          BIGINT          NULL,
    [wUpdDt]          DATETIME        NULL,
    [wCurrRateDivide] NUMERIC (7, 4)  NULL,
    [wToCurrCode]     VARCHAR (5)     NULL,
    CONSTRAINT [PK_GlFxRate] PRIMARY KEY CLUSTERED ([RowID] ASC)
);


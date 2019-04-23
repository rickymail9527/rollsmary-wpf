CREATE TABLE [dbo].[eForeignTranDtlRoll] (
    [RowID]              BIGINT          IDENTITY (1, 1) NOT NULL,
    [wForeignTranDtlRID] BIGINT          NOT NULL,
    [wCapitalType]       VARCHAR (15)    NOT NULL,
    [wCapital]           NUMERIC (18, 4) NOT NULL,
    [wRolling]           NUMERIC (18, 4) NOT NULL,
    [wCommRate]          NUMERIC (18, 4) NOT NULL,
    [wUpdBy]             BIGINT          NOT NULL,
    [wUpdDt]             DATETIME2 (7)   NOT NULL,
    CONSTRAINT [PK_eForeignTranDtlRoll] PRIMARY KEY CLUSTERED ([RowID] ASC)
);


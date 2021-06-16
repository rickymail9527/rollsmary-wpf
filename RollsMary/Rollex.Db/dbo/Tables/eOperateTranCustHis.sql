CREATE TABLE [dbo].[eOperateTranCustHis] (
    [RowID]            BIGINT          IDENTITY (1, 1) NOT NULL,
    [wOperateTranRID]  BIGINT          NOT NULL,
    [wOperateTranDate] DATETIME2 (7)   NOT NULL,
    [wCapitalHKD]      NUMERIC (18, 4) NULL,
    [wRollingHKD]      NUMERIC (18, 4) NULL,
    [wWinLossHKD]      NUMERIC (18, 4) NULL,
    [wUpdBy]           BIGINT          NOT NULL,
    [wUpdDt]           DATETIME2 (7)   NOT NULL,
    [wAddCapital]      VARCHAR (1)     NULL,
    CONSTRAINT [PK_eOperateTranCustHis] PRIMARY KEY CLUSTERED ([RowID] ASC)
);










GO

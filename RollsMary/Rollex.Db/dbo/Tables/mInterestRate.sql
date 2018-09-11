CREATE TABLE [dbo].[mInterestRate] (
    [RowId]         BIGINT          IDENTITY (1, 1) NOT NULL,
    [wYear]         VARCHAR (4)     NOT NULL,
    [wMonth]        VARCHAR (2)     NOT NULL,
    [wInterestRate] NUMERIC (18, 4) NULL,
    [wUpdBy]        BIGINT          NOT NULL,
    [wUpdDt]        DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wCanModify]    CHAR (1)        CONSTRAINT [DF_mInterestRate_wCanModify] DEFAULT ('Y') NOT NULL,
    [wLastCalcDt]   DATETIME2 (7)   NULL,
    [wCurrCode]     VARCHAR (3)     NULL,
    [wLocation]     VARCHAR (15)    NULL,
    [wUserLineGrp]  NVARCHAR (10)   NULL,
    [wLocationGrp]  VARCHAR (15)    NULL,
    CONSTRAINT [PK_mInterestRate] PRIMARY KEY CLUSTERED ([RowId] ASC)
);














GO
CREATE NONCLUSTERED INDEX [PI_mInterestRate01]
    ON [dbo].[mInterestRate]([wYear] ASC, [wMonth] ASC);


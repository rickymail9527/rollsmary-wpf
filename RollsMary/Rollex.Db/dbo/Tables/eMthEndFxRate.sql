CREATE TABLE [dbo].[eMthEndFxRate] (
    [RowID]              BIGINT          NOT NULL,
    [wType]              VARCHAR (20)    CONSTRAINT [DF_eMthEndFxRate_wType] DEFAULT ('') NOT NULL,
    [wYearMth]           VARCHAR (6)     NOT NULL,
    [wCurrCode]          VARCHAR (3)     NOT NULL,
    [wToCurrCode]        VARCHAR (3)     NOT NULL,
    [wFxRate]            NUMERIC (12, 6) NOT NULL,
    [wFxRateDivide]      NUMERIC (12, 6) NOT NULL,
    [wFxRateDaily]       NUMERIC (12, 6) NOT NULL,
    [wFxRateDivideDaily] NUMERIC (12, 6) NOT NULL,
    [wUpdBy]             BIGINT          NOT NULL,
    [wUpdDt]             DATETIME2 (7)   NOT NULL,
    [wLocationGrp]       VARCHAR (15)    NOT NULL,
    [wLineGrp]           NVARCHAR (10)   NOT NULL,
    CONSTRAINT [PK_eMthEndFxRate] PRIMARY KEY CLUSTERED ([RowID] ASC)
);














GO
CREATE NONCLUSTERED INDEX [eMthEndFxRate_idx2]
    ON [dbo].[eMthEndFxRate]([wYearMth] ASC, [wCurrCode] ASC, [wToCurrCode] ASC, [wLineGrp] ASC);


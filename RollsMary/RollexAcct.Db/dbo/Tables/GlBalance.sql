CREATE TABLE [dbo].[GlBalance] (
    [RowID]        BIGINT          IDENTITY (1, 1) NOT NULL,
    [wYearMth]     VARCHAR (6)     NULL,
    [wYear]        SMALLINT        NOT NULL,
    [wMonth]       SMALLINT        NOT NULL,
    [wCompNo]      INT             NULL,
    [wDeptCode]    VARCHAR (25)    NOT NULL,
    [wAcctCode]    VARCHAR (25)    NOT NULL,
    [wShare]       TINYINT         NULL,
    [wCurrCode]    VARCHAR (5)     NOT NULL,
    [wCurAmt]      DECIMAL (18, 6) NOT NULL,
    [wPerAmt]      DECIMAL (18, 6) NOT NULL,
    [wUpdBy]       BIGINT          NULL,
    [wUpdDt]       DATETIME        NULL,
    [wLocationGrp] VARCHAR (10)    NULL,
    CONSTRAINT [PK_GlBalance] PRIMARY KEY CLUSTERED ([RowID] ASC) WITH (FILLFACTOR = 90)
);


GO
CREATE UNIQUE NONCLUSTERED INDEX [PI_GlBalance01]
    ON [dbo].[GlBalance]([wYearMth] ASC, [wCompNo] ASC, [wDeptCode] ASC, [wAcctCode] ASC, [wCurrCode] ASC, [wLocationGrp] ASC);


GO
CREATE UNIQUE NONCLUSTERED INDEX [PI_GlBalance02]
    ON [dbo].[GlBalance]([wYear] ASC, [wMonth] ASC, [wCompNo] ASC, [wDeptCode] ASC, [wAcctCode] ASC, [wCurrCode] ASC, [wLocationGrp] ASC);


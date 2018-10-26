CREATE TABLE [dbo].[eChipIntTmp] (
    [RowID]        BIGINT          IDENTITY (1, 1) NOT NULL,
    [wYear]        VARCHAR (4)     NOT NULL,
    [wMonth]       VARCHAR (2)     NOT NULL,
    [wUpdateDate]  DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wAgentCodeIn] VARCHAR (14)    NOT NULL,
    [wInterest]    NUMERIC (18, 4) NOT NULL,
    [wNormInterst] NUMERIC (18, 4) NULL,
    [wCurrCode]    VARCHAR (3)     NULL,
    [wFxRate]      NUMERIC (12, 6) NULL,
    [wUserLineGrp] NVARCHAR (10)   CONSTRAINT [DF_eChipIntTmp_wUserLineGrp] DEFAULT ('') NULL,
    [wIsDividend]  CHAR (1)        NULL,
    [wLocationGrp] VARCHAR (15)    NULL,
    [wBatch]       VARCHAR (30)    NULL,
    CONSTRAINT [PK__eChipIntTmp] PRIMARY KEY CLUSTERED ([RowID] ASC) WITH (DATA_COMPRESSION = PAGE)
);
















GO
CREATE NONCLUSTERED INDEX [PI_eChipIntTmp01]
    ON [dbo].[eChipIntTmp]([wYear] ASC, [wMonth] ASC) WITH (DATA_COMPRESSION = PAGE);


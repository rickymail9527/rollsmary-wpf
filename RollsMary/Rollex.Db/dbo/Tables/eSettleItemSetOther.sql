CREATE TABLE [dbo].[eSettleItemSetOther] (
    [RowID]        BIGINT          IDENTITY (1, 1) NOT NULL,
    [wCompNo]      INT             NOT NULL,
    [wCageCodeIn]  VARCHAR (14)    NOT NULL,
    [wAgentCodeIn] VARCHAR (14)    NOT NULL,
    [wYearMth]     VARCHAR (6)     NULL,
    [wSetCode]     VARCHAR (15)    NULL,
    [wValue]       NUMERIC (18, 4) NULL,
    [wRemark]      NVARCHAR (200)  NULL,
    [wUpdBy]       BIGINT          NULL,
    [wUpdDt]       DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    [wCurrCode]    VARCHAR (3)     NOT NULL,
    [wFxRate]      NUMERIC (12, 6) NULL,
    CONSTRAINT [PK_eSettleItemSetOther] PRIMARY KEY CLUSTERED ([RowID] ASC) WITH (DATA_COMPRESSION = PAGE)
);
















GO

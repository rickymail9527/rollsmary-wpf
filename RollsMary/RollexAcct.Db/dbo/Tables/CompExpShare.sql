CREATE TABLE [dbo].[CompExpShare] (
    [RowID]          BIGINT         IDENTITY (1, 1) NOT NULL,
    [wCompNo]        INT            NOT NULL,
    [wShareRate]     DECIMAL (9, 3) NOT NULL,
    [wEffectYearMth] VARCHAR (6)    NOT NULL,
    [wExpireYearMth] VARCHAR (6)    NULL,
    [wUpdDt]         DATETIME       NULL,
    [wUpdBy]         BIGINT         NULL,
    [wOrdering]      INT            NULL,
    [wCompGrp]       BIGINT         NULL,
    CONSTRAINT [PK_GlCompExpShare] PRIMARY KEY CLUSTERED ([RowID] ASC)
);


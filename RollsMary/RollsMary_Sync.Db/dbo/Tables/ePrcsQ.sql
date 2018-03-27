CREATE TABLE [dbo].[ePrcsQ] (
    [wRowId]     BIGINT         IDENTITY (1, 1) NOT NULL,
    [wCompNo]    INT            NULL,
    [wPrcsType]  VARCHAR (30)   NULL,
    [wStatus]    VARCHAR (15)   NULL,
    [wOutPath]   NVARCHAR (255) NULL,
    [wResult]    NVARCHAR (200) NULL,
    [wReferNo]   NVARCHAR (50)  NULL,
    [wParam]     NVARCHAR (40)  NULL,
    [wJsonObj]   NTEXT          NULL,
    [wLastUpdDt] DATETIME       NULL,
    [wCrtDt]     DATETIME       NULL,
    [wCrtBy]     BIGINT         NULL,
    [wUpdDt]     DATETIME       NULL,
    [wUpdBy]     BIGINT         NULL,
    CONSTRAINT [PK_enPrcsQ] PRIMARY KEY CLUSTERED ([wRowId] ASC)
);


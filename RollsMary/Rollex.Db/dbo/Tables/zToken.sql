CREATE TABLE [dbo].[zToken] (
    [wRowId]     INT            IDENTITY (1, 1) NOT NULL,
    [wToken]     VARCHAR (64)   NULL,
    [wDtCrt]     DATETIME2 (7)  NULL,
    [wDtLstUsed] DATETIME2 (7)  NULL,
    [wValid]     CHAR (1)       CONSTRAINT [DF_zToken_wValid] DEFAULT ('Y') NULL,
    [wUsrId]     VARCHAR (15)   NULL,
    [wParam]     NVARCHAR (MAX) NULL,
    CONSTRAINT [PK_zToken] PRIMARY KEY CLUSTERED ([wRowId] ASC)
);






GO
CREATE NONCLUSTERED INDEX [missing_index_144294_144293_zToken]
    ON [dbo].[zToken]([wToken] ASC, [wValid] ASC);


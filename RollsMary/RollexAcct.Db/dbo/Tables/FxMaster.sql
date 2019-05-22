CREATE TABLE [dbo].[FxMaster] (
    [RowID]     INT           IDENTITY (1, 1) NOT NULL,
    [wCurrCode] VARCHAR (5)   NOT NULL,
    [wCurrDesc] NVARCHAR (20) NULL,
    [wUpdBy]    BIGINT        NULL,
    [wUpdDt]    DATETIME      NULL,
    CONSTRAINT [PK__GlFxMast__FFEE7451145C0A3F] PRIMARY KEY CLUSTERED ([RowID] ASC) WITH (FILLFACTOR = 90)
);


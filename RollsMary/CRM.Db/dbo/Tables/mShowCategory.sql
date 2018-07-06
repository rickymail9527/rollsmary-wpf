CREATE TABLE [dbo].[mShowCategory] (
    [RowID]    BIGINT        NOT NULL,
    [wShowCat] NVARCHAR (50) NOT NULL,
    [wCode]    VARCHAR (5)   NOT NULL,
    [wSeqNo]   INT           NOT NULL,
    [wStatus]  CHAR (1)      NULL,
    [wCrtDt]   DATETIME2 (7) NOT NULL,
    [wCrtBy]   BIGINT        NOT NULL,
    [wUpdDt]   DATETIME2 (7) NOT NULL,
    [wUpdBy]   BIGINT        NOT NULL,
    CONSTRAINT [PK_mShowCategory] PRIMARY KEY CLUSTERED ([RowID] ASC)
);


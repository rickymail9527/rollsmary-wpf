CREATE TABLE [dbo].[GlHistm] (
    [RowID]        INT          IDENTITY (1, 1) NOT NULL,
    [ghmVouPrefix] NVARCHAR (3) NULL,
    [ghmVouYear]   NVARCHAR (4) NULL,
    [ghmVouNoMm]   NVARCHAR (2) NULL,
    [ghmVouNo]     NVARCHAR (4) NULL,
    [ghmVouDate]   DATETIME     NULL,
    [ghmVouRem]    NTEXT        NULL,
    CONSTRAINT [PK_GlHistm] PRIMARY KEY CLUSTERED ([RowID] ASC) WITH (FILLFACTOR = 90)
);


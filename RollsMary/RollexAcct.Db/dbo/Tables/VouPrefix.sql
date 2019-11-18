CREATE TABLE [dbo].[VouPrefix] (
    [RowID]          BIGINT        IDENTITY (1, 1) NOT NULL,
    [wVouPrefix]     VARCHAR (10)  NOT NULL,
    [wVouPrefixDesc] NVARCHAR (50) NOT NULL,
    [wUpdBy]         BIGINT        NOT NULL,
    [wUpdDt]         DATETIME      NOT NULL,
    CONSTRAINT [PK_GlVouPrefix] PRIMARY KEY CLUSTERED ([RowID] ASC)
);


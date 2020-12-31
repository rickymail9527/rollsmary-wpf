CREATE TABLE [dbo].[CompExpGrp] (
    [RowID]    BIGINT        IDENTITY (1, 1) NOT NULL,
    [wGrpName] NVARCHAR (30) NOT NULL,
    [wUpdBy]   BIGINT        NULL,
    [wUpdDt]   DATETIME2 (7) NULL,
    CONSTRAINT [PK_CompExpGrp] PRIMARY KEY CLUSTERED ([RowID] ASC)
);


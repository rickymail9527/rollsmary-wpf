CREATE TABLE [dbo].[GlVouImage] (
    [RowID]     BIGINT         IDENTITY (1, 1) NOT NULL,
    [wVouId]    INT            NULL,
    [wVouDtlId] INT            NULL,
    [wImageId]  INT            NOT NULL,
    [wData]     NVARCHAR (MAX) NOT NULL,
    [wUpdBy]    BIGINT         NULL,
    [wUpdDt]    DATETIME       NULL,
    CONSTRAINT [PK_GlVouImage] PRIMARY KEY CLUSTERED ([RowID] ASC)
);


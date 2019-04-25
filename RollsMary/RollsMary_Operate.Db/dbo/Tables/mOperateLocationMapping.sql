CREATE TABLE [dbo].[mOperateLocationMapping] (
    [RowID]           BIGINT       IDENTITY (1, 1) NOT NULL,
    [wLocationGrpRid] BIGINT       NOT NULL,
    [wPlaceCode]      VARCHAR (30) NOT NULL,
    CONSTRAINT [mOperateLocationMapping_pk] PRIMARY KEY CLUSTERED ([RowID] ASC),
    CONSTRAINT [UQ_mOperateLocationMapping_wPlaceCode] UNIQUE NONCLUSTERED ([wPlaceCode] ASC)
);


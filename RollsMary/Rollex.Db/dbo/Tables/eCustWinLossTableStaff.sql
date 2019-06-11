CREATE TABLE [dbo].[eCustWinLossTableStaff] (
    [RowID]     BIGINT         NOT NULL,
    [wTableRID] BIGINT         NULL,
    [wFollowBy] BIGINT         NOT NULL,
    [wStartDt]  DATETIME2 (7)  NOT NULL,
    [wEndDt]    DATETIME2 (7)  NULL,
    [wStatus]   CHAR (1)       NOT NULL,
    [wUpdDt]    DATETIME2 (7)  NULL,
    [wAuthBy]   BIGINT         NULL,
    [wRemark]   NVARCHAR (500) NULL,
    PRIMARY KEY CLUSTERED ([RowID] ASC)
);


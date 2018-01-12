CREATE TABLE [test].[tmpDecShareAmt_Fix] (
    [wRowID]           INT            IDENTITY (1, 1) NOT NULL,
    [wDate]            DATETIME       NULL,
    [wTime]            DATETIME       NULL,
    [wHead]            NVARCHAR (255) NULL,
    [wHepler]          NVARCHAR (255) NULL,
    [wAgent]           NVARCHAR (255) NULL,
    [wAgentCName]      NVARCHAR (255) NULL,
    [wSite]            NVARCHAR (255) NULL,
    [wCapital]         FLOAT (53)     NULL,
    [wRatio]           FLOAT (53)     NULL,
    [wRolling]         FLOAT (53)     NULL,
    [wWinLoss]         FLOAT (53)     NULL,
    [wCompWinLoss]     FLOAT (53)     NULL,
    [wCompWinLossDiff] FLOAT (53)     NULL,
    [wCommRate]        FLOAT (53)     NULL,
    [wType]            NVARCHAR (255) NULL,
    [wRemark]          NVARCHAR (255) NULL,
    [wOperateRID]      BIGINT         NULL,
    [wOperateRefNo]    NVARCHAR (20)  NULL,
    [wNotSure]         NCHAR (10)     NULL,
    [wEndDate_New]     DATETIME2 (7)  NULL,
    [wEndDate_Old]     DATETIME2 (7)  NULL,
    [wEndShift_Old]    NVARCHAR (3)   NULL,
    CONSTRAINT [PK_tmpDecShareAmt_Fix] PRIMARY KEY CLUSTERED ([wRowID] ASC)
);




CREATE TABLE [dbo].[tmpSyncSettle] (
    [RowID]           BIGINT         IDENTITY (1, 1) NOT NULL,
    [wOperateTranRID] BIGINT         NOT NULL,
    [wIsSync]         VARCHAR (1)    NOT NULL,
    [wIsSettled]      VARCHAR (1)    NOT NULL,
    [wCreateDate]     DATETIME       CONSTRAINT [DF_tmpSyncSettle_wCreateDate] DEFAULT (getdate()) NOT NULL,
    [wSyncDate]       DATETIME       NULL,
    [wSettledDate]    DATETIME       NULL,
    [wRemark]         NVARCHAR (500) NULL,
    [wIsSectionReady] VARCHAR (1)    NULL,
    [wUpdSectionDate] DATETIME       NULL,
    CONSTRAINT [PK_tmpSyncSettle] PRIMARY KEY CLUSTERED ([RowID] ASC)
);


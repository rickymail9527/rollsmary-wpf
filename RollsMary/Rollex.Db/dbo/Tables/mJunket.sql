CREATE TABLE [dbo].[mJunket] (
    [RowID]       BIGINT        NOT NULL,
    [wCompNo]     INT           NOT NULL,
    [wJunketCode] VARCHAR (10)  DEFAULT ('') NOT NULL,
    [wCName]      NVARCHAR (50) DEFAULT ('') NOT NULL,
    [wEName]      VARCHAR (50)  DEFAULT ('') NOT NULL,
    [wStatus]     CHAR (1)      DEFAULT ('A') NOT NULL,
    [wUpdBy]      BIGINT        DEFAULT ((0)) NOT NULL,
    [wUpdDt]      DATETIME2 (7) DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    PRIMARY KEY CLUSTERED ([RowID] ASC)
);


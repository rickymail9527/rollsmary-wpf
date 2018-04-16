CREATE TABLE [dbo].[mEvent] (
    [RowID]      BIGINT         NOT NULL,
    [wName]      NVARCHAR (100) NOT NULL,
    [wStartDate] DATE           NOT NULL,
    [wEndDate]   DATE           NOT NULL,
    [wType]      VARCHAR (10)   DEFAULT ('MD') NOT NULL,
    [wColorRGB]  VARCHAR (7)    NOT NULL,
    [wStatus]    VARCHAR (20)   NOT NULL,
    [wCrtDt]     DATETIME2 (7)  NOT NULL,
    [wCrtBy]     BIGINT         NOT NULL,
    [wUpdDt]     DATETIME2 (7)  NOT NULL,
    [wUpdBy]     BIGINT         NOT NULL,
    [wCode]      NVARCHAR (30)  NULL,
    PRIMARY KEY CLUSTERED ([RowID] ASC)
);




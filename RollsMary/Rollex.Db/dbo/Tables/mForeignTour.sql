CREATE TABLE [dbo].[mForeignTour] (
    [RowID]               BIGINT          NOT NULL,
    [wCompNo]             INT             NOT NULL,
    [wCageCodeIn]         VARCHAR (14)    NOT NULL,
    [wDate]               DATE            NOT NULL,
    [wForeignTourNo]      VARCHAR (20)    NOT NULL,
    [wTourType]           VARCHAR (10)    NOT NULL,
    [wGameSite]           VARCHAR (30)    NOT NULL,
    [wStartDate]          DATE            NOT NULL,
    [wAgentCodeIn]        VARCHAR (14)    NOT NULL,
    [wRemark]             NVARCHAR (1000) NULL,
    [wUpdBy]              BIGINT          NOT NULL,
    [wUpdDt]              DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wStatus]             CHAR (1)        NULL,
    [wTerminatedDateTime] DATETIME2 (7)   NULL,
    CONSTRAINT [PK_mForeignTour] PRIMARY KEY CLUSTERED ([RowID] ASC)
);












GO

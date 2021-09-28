CREATE TABLE [dbo].[mQueryNotification] (
    [RowID]              BIGINT         IDENTITY (1, 1) NOT NULL,
    [wDBName]            VARCHAR (50)   NOT NULL,
    [wTableName]         VARCHAR (50)   NOT NULL,
    [wStatus]            CHAR (1)       NOT NULL,
    [wType]              VARCHAR (50)   NOT NULL,
    [wQueryName]         VARCHAR (100)  NOT NULL,
    [wObserveCmd]        VARCHAR (1000) NOT NULL,
    [wAnalyseCmd]        VARCHAR (1000) NOT NULL,
    [wLastestUpdateTime] DATETIME2 (7)  NULL,
    [wLastRowID]         BIGINT         NULL,
    [wNoticeID]          VARCHAR (100)  NOT NULL,
    [wExtraCondition]    VARCHAR (100)  NULL,
    CONSTRAINT [PK_mQueryNotification] PRIMARY KEY CLUSTERED ([RowID] ASC)
);








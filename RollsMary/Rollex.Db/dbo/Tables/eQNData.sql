CREATE TABLE [dbo].[eQNData] (
    [RowID]        BIGINT         IDENTITY (1, 1) NOT NULL,
    [wCompNo]      INT            NOT NULL,
    [wUsrId]       VARCHAR (15)   NOT NULL,
    [wMachineName] VARCHAR (200)  NOT NULL,
    [wPushData]    VARCHAR (1000) NOT NULL,
    [wUpdDt]       DATETIME2 (7)  NOT NULL
);


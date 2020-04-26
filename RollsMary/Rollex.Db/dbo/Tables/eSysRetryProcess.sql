CREATE TABLE [dbo].[eSysRetryProcess] (
    [RowID]        BIGINT         NOT NULL,
    [wCurDateTime] DATETIME2 (7)  NULL,
    [wType]        VARCHAR (15)   NOT NULL,
    [wProcessName] VARCHAR (50)   NULL,
    [wState]       VARCHAR (10)   NULL,
    [wTranNo]      VARCHAR (14)   NULL,
    [wRefNo]       VARCHAR (200)  NULL,
    [wQueryStr]    NVARCHAR (MAX) NULL,
    [wPostData]    NVARCHAR (MAX) NULL,
    [wResponse]    NVARCHAR (MAX) NULL,
    [wFailCnt]     INT            NULL,
    [wStatus]      CHAR (1)       NULL,
    [wUpdDt]       DATETIME2 (7)  NULL
);


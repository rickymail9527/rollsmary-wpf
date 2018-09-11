CREATE TABLE [dbo].[eQueProcsDone] (
    [RowID]      BIGINT         IDENTITY (1, 1) NOT NULL,
    [wCompNo]    INT            NULL,
    [wProcsType] VARCHAR (50)   NULL,
    [wSpName]    VARCHAR (50)   NULL,
    [wSpParam]   NVARCHAR (MAX) NULL,
    [wStatus]    VARCHAR (1)    DEFAULT ('O') NULL,
    [wCrtDt]     DATETIME2 (7)  DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    [wCrtBy]     BIGINT         NULL,
    [wUpdDt]     DATETIME2 (7)  NULL,
    [wUpdBy]     BIGINT         NULL,
    [wOrigRowID] BIGINT         NOT NULL,
    [wResponse]  NVARCHAR (MAX) NULL,
    [wPriority]  INT            DEFAULT ((5)) NOT NULL,
    PRIMARY KEY CLUSTERED ([RowID] ASC)
);







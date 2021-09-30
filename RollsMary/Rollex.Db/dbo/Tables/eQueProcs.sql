CREATE TABLE [dbo].[eQueProcs] (
    [RowID]      BIGINT         NOT NULL,
    [wCompNo]    INT            NULL,
    [wProcsType] VARCHAR (50)   NULL,
    [wSpName]    VARCHAR (50)   NULL,
    [wSpParam]   NVARCHAR (MAX) NULL,
    [wStatus]    VARCHAR (1)    CONSTRAINT [DF__eQueProcs__wStat__1D3212B9] DEFAULT ('O') NULL,
    [wCrtDt]     DATETIME2 (7)  CONSTRAINT [DF__eQueProcs__wCrtD__1E2636F2] DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    [wCrtBy]     BIGINT         NULL,
    [wUpdDt]     DATETIME2 (7)  NULL,
    [wUpdBy]     BIGINT         NULL,
    [wResponse]  NVARCHAR (MAX) NULL,
    [wPriority]  INT            DEFAULT ((5)) NOT NULL,
    CONSTRAINT [PK__eQueProc__FFEE745187F9B8F9] PRIMARY KEY CLUSTERED ([RowID] ASC)
);










CREATE TABLE [dbo].[eEvent] (
    [RowID]         BIGINT         NOT NULL,
    [wName]         NVARCHAR (100) NOT NULL,
    [wCurDateTime]  DATETIME2 (7)  CONSTRAINT [DF__eEvent__wCurDate__3CEDE290] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wDeptRid]      BIGINT         NOT NULL,
    [wStartDate]    DATETIME2 (7)  NOT NULL,
    [wEndDate]      DATETIME2 (7)  NOT NULL,
    [wGiftExpireDt] DATETIME2 (7)  NOT NULL,
    [wStatus]       CHAR (1)       CONSTRAINT [DF__eEvent__wStatus__3DE206C9] DEFAULT ('A') NOT NULL,
    [wUpdBy]        BIGINT         NOT NULL,
    [wUpdDt]        DATETIME2 (7)  CONSTRAINT [DF__eEvent__wUpdDt__3ED62B02] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    CONSTRAINT [PK__eEvent__FFEE7451CD9E4250] PRIMARY KEY CLUSTERED ([RowID] ASC)
);


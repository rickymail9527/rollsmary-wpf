CREATE TABLE [dbo].[mUsrLog] (
    [RowID]                BIGINT        IDENTITY (1, 1) NOT NULL,
    [wUserRID]             BIGINT        NOT NULL,
    [wPass]                VARCHAR (64)  NOT NULL,
    [wActionCode]          VARCHAR (64)  NULL,
    [wUpdDt]               DATETIME2 (7) DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    [wUpdBy]               BIGINT        NULL,
    [wStaffCardActionCode] VARCHAR (64)  NULL,
    CONSTRAINT [PK_mUsrLog] PRIMARY KEY CLUSTERED ([RowID] ASC) ON [PRIMARY]
);












GO
CREATE NONCLUSTERED INDEX [PI_mUsrLog01]
    ON [dbo].[mUsrLog]([wActionCode] ASC)
    ON [PRIMARY];


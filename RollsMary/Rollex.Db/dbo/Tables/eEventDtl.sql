CREATE TABLE [dbo].[eEventDtl] (
    [RowID]         BIGINT        NOT NULL,
    [wCurDateTime]  DATETIME2 (7) NOT NULL,
    [wEventRid]     BIGINT        NOT NULL,
    [wEventRuleRid] BIGINT        NOT NULL,
    [wStatus]       CHAR (1)      DEFAULT ('A') NOT NULL,
    [wUpdBy]        BIGINT        NOT NULL,
    [wUpdDt]        DATETIME2 (7) DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    PRIMARY KEY CLUSTERED ([RowID] ASC)
);


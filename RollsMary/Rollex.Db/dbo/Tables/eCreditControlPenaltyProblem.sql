CREATE TABLE [dbo].[eCreditControlPenaltyProblem] (
    [RowID]           BIGINT          NOT NULL,
    [wCompNo]         INT             NOT NULL,
    [wCageCodeIn]     VARCHAR (14)    NOT NULL,
    [wCurDateTime]    DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wDate]           DATE            NOT NULL,
    [wShift]          CHAR (1)        NOT NULL,
    [wPeriodCodeIn]   VARCHAR (14)    NOT NULL,
    [wAgentCodeIn]    VARCHAR (14)    NOT NULL,
    [wInputDate]      DATE            NOT NULL,
    [wPenaltyProblem] NVARCHAR (1000) CONSTRAINT [DF__eCreditCo__wPena__5F815B08] DEFAULT ('') NOT NULL,
    [wRemark]         NVARCHAR (1000) CONSTRAINT [DF__eCreditCo__wRema__60757F41] DEFAULT ('') NOT NULL,
    [wUpdBy]          BIGINT          NOT NULL,
    [wUpdDt]          DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    PRIMARY KEY CLUSTERED ([RowID] ASC)
);




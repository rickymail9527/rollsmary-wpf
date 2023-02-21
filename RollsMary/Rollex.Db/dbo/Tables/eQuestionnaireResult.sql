CREATE TABLE [dbo].[eQuestionnaireResult] (
    [RowID]        BIGINT         NOT NULL,
    [wAgentCodeIn] VARCHAR (14)   NOT NULL,
    [wCompNo]      INT            NOT NULL,
    [wVersion]     INT            NOT NULL,
    [wQuestion]    VARCHAR (5)    NOT NULL,
    [wValue]       VARCHAR (100)  NOT NULL,
    [wOtherValue]  NVARCHAR (200) NOT NULL,
    [wHandledBy]   BIGINT         NOT NULL,
    [wApprovedBy]  BIGINT         NOT NULL,
    [wUpdBy]       BIGINT         NOT NULL,
    [wUpdDt]       DATETIME2 (7)  NOT NULL,
    CONSTRAINT [PK_wQuestionnaireResult] PRIMARY KEY CLUSTERED ([RowID] ASC)
);


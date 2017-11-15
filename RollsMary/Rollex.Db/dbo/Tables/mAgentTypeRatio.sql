CREATE TABLE [dbo].[mAgentTypeRatio] (
    [RowID]            BIGINT          NOT NULL,
    [wAgentCodeIn]     VARCHAR (14)    NOT NULL,
    [wAgentCount]      INT             NOT NULL,
    [wGamblersCount]   INT             NOT NULL,
    [wAgentCapital]    NUMERIC (22, 4) NOT NULL,
    [wGamblersCapital] NUMERIC (22, 4) NOT NULL,
    [wYearMonth]       VARCHAR (6)     NOT NULL,
    [wType]            VARCHAR (10)    NOT NULL,
    [wUpdBy]           BIGINT          NOT NULL,
    [wUpdDt]           DATETIME2 (7)   NOT NULL,
    CONSTRAINT [PK_mAgentTypeRatio] PRIMARY KEY CLUSTERED ([RowID] ASC) ON [PRIMARY]
);




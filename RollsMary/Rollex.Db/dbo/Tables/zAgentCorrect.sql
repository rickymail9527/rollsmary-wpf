CREATE TABLE [dbo].[zAgentCorrect] (
    [RowID]        INT           IDENTITY (1, 1) NOT NULL,
    [wIntroCode]   NVARCHAR (18) NULL,
    [wIntroName]   NVARCHAR (40) NULL,
    [wIntroCodeIn] NVARCHAR (18) NULL,
    [wAgentCode]   NVARCHAR (20) NULL,
    [wAgentName]   NVARCHAR (40) NULL,
    [wAgentCodeIn] NVARCHAR (18) NULL,
    [wUpperCode]   NVARCHAR (20) NULL,
    [wUpperName]   NVARCHAR (40) NULL,
    [wUpperCodeIn] NVARCHAR (18) NULL,
    CONSTRAINT [PK_zAgentCorrect] PRIMARY KEY CLUSTERED ([RowID] ASC) WITH (DATA_COMPRESSION = PAGE)
);






CREATE TABLE [dbo].[eLevListSummary] (
    [RowID]            BIGINT        IDENTITY (1, 1) NOT NULL,
    [wAgentCodeIn]     VARCHAR (14)  NULL,
    [wLvlAgentCodeIn]  VARCHAR (14)  NULL,
    [wType]            VARCHAR (10)  NULL,
    [wLevel]           INT           NULL,
    [wIsShare]         INT           NULL,
    [wShareLevel]      INT           NULL,
    [wShareLevel_Grp]  INT           NULL,
    [wLvlShareLevel]   INT           NULL,
    [wGroupHasCapital] BIT           NULL,
    [wSHRGroup]        VARCHAR (14)  NULL,
    [wAgentCodeIn_Grp] VARCHAR (14)  NULL,
    [wEffectYearMth]   VARCHAR (6)   CONSTRAINT [DF__eLevListS__wEffe__59FE5733] DEFAULT ('') NULL,
    [wCrtBy]           BIGINT        NULL,
    [wCrtDt]           DATETIME2 (7) NULL,
    [wUpdBy]           BIGINT        NULL,
    [wUpdDt]           DATETIME2 (7) DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    CONSTRAINT [PK_eLevListSummary] PRIMARY KEY CLUSTERED ([RowID] ASC)
);














GO
CREATE NONCLUSTERED INDEX [IX_eLevListSummary_wEffectYearMth]
    ON [dbo].[eLevListSummary]([wEffectYearMth] ASC)
    INCLUDE([wAgentCodeIn], [wGroupHasCapital], [wIsShare], [wLevel], [wLvlAgentCodeIn], [wLvlShareLevel], [wShareLevel], [wShareLevel_Grp], [wSHRGroup], [wType]);


CREATE TABLE [dbo].[mAgentFollow] (
    [RowID]        BIGINT        NOT NULL,
    [wCurDateTime] DATETIME2 (7) NOT NULL,
    [wAgentCodeIn] VARCHAR (14)  NOT NULL,
    [wDeptRid]     BIGINT        NOT NULL,
    [wTeamRid]     BIGINT        NOT NULL,
    [wStatus]      CHAR (1)      CONSTRAINT [DF_mAgentFollow_wStatus] DEFAULT ('T') NOT NULL,
    [wUpdBy]       BIGINT        NOT NULL,
    [wUpdDt]       DATETIME2 (7) NOT NULL,
    [wYearMth]     VARCHAR (6)   CONSTRAINT [DF_mAgentFollow_wYearMth] DEFAULT ('') NOT NULL,
    [wOrgRID]      BIGINT        CONSTRAINT [DF_mAgentFollow_wOrgRid] DEFAULT ((0)) NOT NULL,
    CONSTRAINT [PK_mAgentFollow] PRIMARY KEY CLUSTERED ([RowID] ASC)
);




GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'Empty String = Current', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mAgentFollow', @level2type = N'COLUMN', @level2name = N'wYearMth';


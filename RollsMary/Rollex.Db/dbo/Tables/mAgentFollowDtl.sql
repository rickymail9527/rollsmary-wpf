CREATE TABLE [dbo].[mAgentFollowDtl] (
    [RowID]           BIGINT        NOT NULL,
    [wAgentFollowRid] BIGINT        NOT NULL,
    [wUsrRid]         BIGINT        NOT NULL,
    [wStatus]         CHAR (1)      CONSTRAINT [DF_mAgentFollowDtl_wStatus] DEFAULT ('T') NOT NULL,
    [wUpdBy]          BIGINT        NOT NULL,
    [wUpdDt]          DATETIME2 (7) NOT NULL,
    [wYearMth]        VARCHAR (6)   CONSTRAINT [DF_mAgentFollowDtl_wYearMth] DEFAULT ('') NOT NULL,
    [wOrgRID]         BIGINT        CONSTRAINT [DF_mAgentFollowDtl_wOrgRID] DEFAULT ((0)) NOT NULL,
    [wIsMainInCharge] CHAR (1)      CONSTRAINT [DF_mAgentFollowDtl_wIsMainInCharge] DEFAULT ('N') NOT NULL,
    CONSTRAINT [PK_mAgentFollowDtl] PRIMARY KEY CLUSTERED ([RowID] ASC) ON [PRIMARY]
);






GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'Empty String = Current', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mAgentFollowDtl', @level2type = N'COLUMN', @level2name = N'wYearMth';


CREATE TABLE [dbo].[eTeamMembers] (
    [RowID]     BIGINT        NOT NULL,
    [wTeamRID]  BIGINT        NOT NULL,
    [wUsrRID]   BIGINT        NOT NULL,
    [wCreateDt] DATETIME2 (7) NOT NULL,
    [wStatus]   CHAR (1)      NOT NULL,
    [wYearMth]  VARCHAR (6)   CONSTRAINT [DF_eTeamMembers_wYearMth] DEFAULT ('') NOT NULL,
    [wOrgRID]   BIGINT        CONSTRAINT [DF_eTeamMembers_wOrgRID] DEFAULT ((0)) NOT NULL,
    [wRole]     VARCHAR (10)  CONSTRAINT [DF_eTeamMembers_wRole] DEFAULT ('MEMBER') NOT NULL,
    CONSTRAINT [PK_eTeamMembers] PRIMARY KEY CLUSTERED ([RowID] ASC) ON [PRIMARY]
);












GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'Empty String = Current', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eTeamMembers', @level2type = N'COLUMN', @level2name = N'wYearMth';


GO
CREATE NONCLUSTERED INDEX [PI_eTeamMembers01]
    ON [dbo].[eTeamMembers]([wYearMth] ASC, [wStatus] ASC, [wTeamRID] ASC)
    ON [PRIMARY];


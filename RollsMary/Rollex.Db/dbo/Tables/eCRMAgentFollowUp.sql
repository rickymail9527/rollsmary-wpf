CREATE TABLE [dbo].[eCRMAgentFollowUp] (
    [RowID]          BIGINT         NOT NULL,
    [wAgentCodeIn]   VARCHAR (14)   NOT NULL,
    [wTeamRID]       BIGINT         NOT NULL,
    [wIsDenyContact] CHAR (1)       NOT NULL,
    [wRemark]        NVARCHAR (100) CONSTRAINT [DF__eCRMAgent__wRema__741D5092] DEFAULT ('') NOT NULL,
    [wSortSeqNo]     INT            NOT NULL,
    [wUpdBy]         BIGINT         NOT NULL,
    [wUpdDt]         DATETIME2 (7)  NOT NULL,
    [wLineGrp]       NVARCHAR (10)  NOT NULL,
    CONSTRAINT [PK_eCRMAgentFollowUp] PRIMARY KEY CLUSTERED ([RowID] ASC)
);




GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'排序', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eCRMAgentFollowUp', @level2type = N'COLUMN', @level2name = N'wSortSeqNo';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'refer to dbo.eTeamMembers.RowID', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eCRMAgentFollowUp', @level2type = N'COLUMN', @level2name = N'wTeamRID';


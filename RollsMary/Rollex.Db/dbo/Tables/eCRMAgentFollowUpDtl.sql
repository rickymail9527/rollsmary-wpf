CREATE TABLE [dbo].[eCRMAgentFollowUpDtl] (
    [RowID]        BIGINT NOT NULL,
    [wFollowUpRID] BIGINT NOT NULL,
    [wUsrRID]      BIGINT NOT NULL,
    [wSortSeqNo]   INT    NOT NULL,
    CONSTRAINT [PK_eCRMAgentFollowUpDtl] PRIMARY KEY CLUSTERED ([RowID] ASC)
);




GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'只記錄(eTeamMembers.wUsrRID) , 有參與的員工RID', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eCRMAgentFollowUpDtl', @level2type = N'COLUMN', @level2name = N'wUsrRID';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'refer to dbo.eCRMAgentFollowUp.RowID', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eCRMAgentFollowUpDtl', @level2type = N'COLUMN', @level2name = N'wFollowUpRID';


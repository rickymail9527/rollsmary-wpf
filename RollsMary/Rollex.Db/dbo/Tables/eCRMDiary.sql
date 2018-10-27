CREATE TABLE [dbo].[eCRMDiary] (
    [RowID]           BIGINT          NOT NULL,
    [wParentRID]      BIGINT          NOT NULL,
    [wType]           VARCHAR (10)    NOT NULL,
    [wSeqNo]          INT             NOT NULL,
    [wDate]           DATETIME2 (7)   NOT NULL,
    [wTitle]          NVARCHAR (50)   NOT NULL,
    [wRefRID]         BIGINT          NOT NULL,
    [wDeptRID]        BIGINT          NOT NULL,
    [wAgentCodeIn]    VARCHAR (14)    NOT NULL,
    [wRelateToType]   VARCHAR (10)    NOT NULL,
    [wRelateToRID]    BIGINT          NOT NULL,
    [wCaseDate]       DATETIME2 (7)   NULL,
    [wIsHighPriority] CHAR (1)        NOT NULL,
    [wStatus]         CHAR (1)        NOT NULL,
    [wCreateBy]       BIGINT          NOT NULL,
    [wCreateDt]       DATETIME2 (7)   NOT NULL,
    [wLineGrp]        NVARCHAR (10)   NOT NULL,
    [wRemark]         NVARCHAR (2000) NOT NULL,
    [wUpdBy]          BIGINT          NOT NULL,
    [wUpdDt]          DATETIME2 (7)   NOT NULL,
    CONSTRAINT [PK_eCRMDiary] PRIMARY KEY CLUSTERED ([RowID] ASC)
);




GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'日誌內容', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eCRMDiary', @level2type = N'COLUMN', @level2name = N'wRemark';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'建立時間', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eCRMDiary', @level2type = N'COLUMN', @level2name = N'wCreateDt';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'建立人', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eCRMDiary', @level2type = N'COLUMN', @level2name = N'wCreateBy';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'如Header ===> C =Close已過期 , Open=使用中, 如Detail C=已處理, O=未處理', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eCRMDiary', @level2type = N'COLUMN', @level2name = N'wStatus';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'是否高度重視事件 (N=唔重要, Y=重要)', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eCRMDiary', @level2type = N'COLUMN', @level2name = N'wIsHighPriority';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'案件發生時間/日期', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eCRMDiary', @level2type = N'COLUMN', @level2name = N'wCaseDate';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'涉及人物RowID', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eCRMDiary', @level2type = N'COLUMN', @level2name = N'wRelateToRID';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'涉及人物類型', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eCRMDiary', @level2type = N'COLUMN', @level2name = N'wRelateToType';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'Department RID', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eCRMDiary', @level2type = N'COLUMN', @level2name = N'wDeptRID';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'標題', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eCRMDiary', @level2type = N'COLUMN', @level2name = N'wTitle';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'每日Sql Schedule Jobs task to create a Set by Current Date (yyyy-mm-dd) by Active''s mCRMCounter', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eCRMDiary', @level2type = N'COLUMN', @level2name = N'wDate';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'Diary Type e.g. ===> COUNTER 場館', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eCRMDiary', @level2type = N'COLUMN', @level2name = N'wType';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'refer to the header RID in same table', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eCRMDiary', @level2type = N'COLUMN', @level2name = N'wParentRID';


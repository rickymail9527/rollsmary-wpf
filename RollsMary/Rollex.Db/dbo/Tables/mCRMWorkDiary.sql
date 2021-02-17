CREATE TABLE [dbo].[mCRMWorkDiary] (
    [RowID]                       BIGINT         NOT NULL,
    [wDepartmentRID]              BIGINT         NOT NULL,
    [wCompNo]                     INT            NOT NULL,
    [wParentRID]                  BIGINT         NOT NULL,
    [wChildRID]                   BIGINT         NOT NULL,
    [wAgentCodeIn]                VARCHAR (14)   NOT NULL,
    [wRefNo]                      VARCHAR (10)   NOT NULL,
    [wDate]                       DATETIME2 (7)  NOT NULL,
    [wBusinessContent]            NVARCHAR (100) NOT NULL,
    [wBusinessContentDescription] NVARCHAR (400) NOT NULL,
    [wDescription]                NVARCHAR (400) NOT NULL,
    [wResident]                   CHAR (1)       NOT NULL,
    [wUpdBy]                      BIGINT         NOT NULL,
    [wUpdDt]                      DATETIME2 (7)  NOT NULL,
    [wStatus]                     CHAR (1)       NOT NULL,
    CONSTRAINT [PK_mCRMWorkDiary] PRIMARY KEY CLUSTERED ([RowID] ASC)
);






GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'CRM工作日誌管理 - 狀態: [A]ctivated or [T]erminated', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMWorkDiary', @level2type = N'COLUMN', @level2name = N'wStatus';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'CRM工作日誌管理 - 更改日期', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMWorkDiary', @level2type = N'COLUMN', @level2name = N'wUpdDt';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'CRM工作日誌管理 - 經手人', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMWorkDiary', @level2type = N'COLUMN', @level2name = N'wUpdBy';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'CRM工作日誌管理 - 駐場: [Y]es or [N]o', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMWorkDiary', @level2type = N'COLUMN', @level2name = N'wResident';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'CRM工作日誌管理 - 描述 Free Text 400 chars long', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMWorkDiary', @level2type = N'COLUMN', @level2name = N'wDescription';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'CRM工作日誌管理 - 業務內容詳細資料 Free Text 400 chars long', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMWorkDiary', @level2type = N'COLUMN', @level2name = N'wBusinessContentDescription';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'CRM工作日誌管理 - 業務內容 Free Text 100 chars long', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMWorkDiary', @level2type = N'COLUMN', @level2name = N'wBusinessContent';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'CRM工作日誌管理 - 發單日期', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMWorkDiary', @level2type = N'COLUMN', @level2name = N'wDate';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'CRM工作日誌管理 - CRM 消息單RefNo', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMWorkDiary', @level2type = N'COLUMN', @level2name = N'wRefNo';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'CRM工作日誌管理 - wAgentCodeIn from mAgent', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMWorkDiary', @level2type = N'COLUMN', @level2name = N'wAgentCodeIn';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'CRM工作日誌管理 - RowID from mCRMParentChild table where wParentRID != 0', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMWorkDiary', @level2type = N'COLUMN', @level2name = N'wChildRID';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'CRM工作日誌管理 - RowID from mCRMParentChild table where wParentRID=0', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMWorkDiary', @level2type = N'COLUMN', @level2name = N'wParentRID';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'CRM工作日誌管理 - wCompNo from mCompany table', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMWorkDiary', @level2type = N'COLUMN', @level2name = N'wCompNo';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'CRM工作日誌管理 - RowID from mDepartment table', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMWorkDiary', @level2type = N'COLUMN', @level2name = N'wDepartmentRID';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'CRM工作日誌管理 - RowID', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMWorkDiary', @level2type = N'COLUMN', @level2name = N'RowID';


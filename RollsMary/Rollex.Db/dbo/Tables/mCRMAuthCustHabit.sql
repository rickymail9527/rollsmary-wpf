CREATE TABLE [dbo].[mCRMAuthCustHabit] (
    [RowID]           BIGINT         NOT NULL,
    [wRole]           CHAR (1)       NOT NULL,
    [wAuthCustRID]    BIGINT         NOT NULL,
    [wHabitParentRID] BIGINT         NOT NULL,
    [wHabitChildRID]  BIGINT         NOT NULL,
    [wFeel]           CHAR (1)       NOT NULL,
    [wStatus]         CHAR (1)       NOT NULL,
    [wRemark]         NVARCHAR (500) CONSTRAINT [DF_mCRMAuthCustHabit_wRemark] DEFAULT ('') NOT NULL,
    [wCreateBy]       BIGINT         NOT NULL,
    [wUpdBy]          BIGINT         NOT NULL,
    [wUpdDt]          DATETIME2 (7)  NOT NULL,
    CONSTRAINT [PK_mCRMAuthCustHabit] PRIMARY KEY CLUSTERED ([RowID] ASC)
);




GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'客人/授權人喜好表記錄管理 -  wUpdDt 經手日期', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAuthCustHabit', @level2type = N'COLUMN', @level2name = N'wUpdDt';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'客人/授權人喜好表記錄管理 -  wUpdBy 經手人', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAuthCustHabit', @level2type = N'COLUMN', @level2name = N'wUpdBy';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'客人/授權人喜好表記錄管理 -  wCreateBy ', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAuthCustHabit', @level2type = N'COLUMN', @level2name = N'wCreateBy';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'客人/授權人喜好表記錄管理 -  wRemark 備註', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAuthCustHabit', @level2type = N'COLUMN', @level2name = N'wRemark';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'客人/授權人喜好表記錄管理 -  wStatus from mCRMAuthCustHabit  in CRM - ''A''ctivate/''T''erminated', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAuthCustHabit', @level2type = N'COLUMN', @level2name = N'wStatus';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'客人/授權人喜好表記錄管理 -  wFeel from mCRMAuthCustHabit  in CRM (SELECT wCode FROM dbo.mCRMLookUp AS mclu WHERE mclu.wType = ''HABIT_OPTION'' AND wActive = ''Y'')', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAuthCustHabit', @level2type = N'COLUMN', @level2name = N'wFeel';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'客人/授權人喜好表記錄管理 - wHabitChildRID from mCRMAuthCustHabit  in CRM - RowID from mCRMParentChild where the wType = ''HABIT'' and wParentRID != 0', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAuthCustHabit', @level2type = N'COLUMN', @level2name = N'wHabitChildRID';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'客人/授權人喜好表記錄管理 - 喜好類型 (SELECT mcpc.RowID FROM dbo.mCRMParentChild AS mcpc WHERE wType = ''HABIT'' AND wStatus = ''A'' AND mcpc.wParentRID = 0)', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAuthCustHabit', @level2type = N'COLUMN', @level2name = N'wHabitParentRID';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'客人/授權人喜好表記錄管理 - wAuthCustRID from mCRMAuthCustHabit in CRM - RowID from mAgent table where wType = ''AUTH'' UNION RowID from mCustomer ', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAuthCustHabit', @level2type = N'COLUMN', @level2name = N'wAuthCustRID';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'客人/授權人喜好表記錄管理 - wRole from mCRMAuthCustHabit in CRM - ''C''ustomer / ''A''uthorizer', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAuthCustHabit', @level2type = N'COLUMN', @level2name = N'wRole';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'客人/授權人喜好表記錄管理 - RowID BigInt', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAuthCustHabit', @level2type = N'COLUMN', @level2name = N'RowID';


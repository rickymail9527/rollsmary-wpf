CREATE TABLE [dbo].[mCRMParentChild] (
    [RowID]      BIGINT        NOT NULL,
    [wParentRID] BIGINT        NOT NULL,
    [wType]      VARCHAR (40)  NOT NULL,
    [wCName]     NVARCHAR (30) NOT NULL,
    [wEName]     VARCHAR (40)  NOT NULL,
    [wStatus]    CHAR (1)      NOT NULL,
    [wUpdBy]     BIGINT        NOT NULL,
    [wUpdDt]     DATETIME2 (7) NOT NULL,
    [wSearchKey] NVARCHAR (40) NOT NULL,
    [wOption]    VARCHAR (30)  NOT NULL,
    CONSTRAINT [PK_mCRMParentChild] PRIMARY KEY CLUSTERED ([RowID] ASC)
);






GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'dbo.mCRMParentChild - wUpdDt', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMParentChild', @level2type = N'COLUMN', @level2name = N'wUpdDt';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'dbo.mCRMParentChild - wUpdBy', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMParentChild', @level2type = N'COLUMN', @level2name = N'wUpdBy';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'dbo.mCRMParentChild - ''A''ctivated/ ''T''erminated', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMParentChild', @level2type = N'COLUMN', @level2name = N'wStatus';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'dbo.mCRMParentChild - Name in English', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMParentChild', @level2type = N'COLUMN', @level2name = N'wEName';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'dbo.mCRMParentChild - Name in Chinese', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMParentChild', @level2type = N'COLUMN', @level2name = N'wCName';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'dbo.mCRMParentChild - wType for classify the type', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMParentChild', @level2type = N'COLUMN', @level2name = N'wType';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'dbo.mCRMParentChild - ParentRID for joining, 0 if it is Parent', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMParentChild', @level2type = N'COLUMN', @level2name = N'wParentRID';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'dbo.mCRMParentChild - RowID', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMParentChild', @level2type = N'COLUMN', @level2name = N'RowID';


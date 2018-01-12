CREATE TABLE [dbo].[mCRMAuthCustRelationship] (
    [RowID]            BIGINT         NOT NULL,
    [wAgentCodeIn1]    VARCHAR (14)   NOT NULL,
    [wAuthCustRID1]    BIGINT         NOT NULL,
    [wAgentCodeIn2]    VARCHAR (14)   NOT NULL,
    [wAuthCustRID2]    BIGINT         NOT NULL,
    [wRelationshipRID] BIGINT         NOT NULL,
    [wRemark]          NVARCHAR (500) CONSTRAINT [DF_mCRMAgentOrCustRelationship_wRemark] DEFAULT ('') NOT NULL,
    [wStatus]          CHAR (1)       CONSTRAINT [DF_mCRMAgentOrCustRelationship_wStatus] DEFAULT ('A') NOT NULL,
    [wUpdBy]           BIGINT         CONSTRAINT [DF_mCRMAgentOrCustRelationship_wUpdBy] DEFAULT ((0)) NOT NULL,
    [wUpdDt]           DATETIME2 (7)  CONSTRAINT [DF_mCRMAgentOrCustRelationship_wUpdDt] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    CONSTRAINT [PK_mCRMAuthCustRelationship] PRIMARY KEY CLUSTERED ([RowID] ASC)
);




GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'客人/授權人之間的關係記錄 - 經手時間 (Default: fnUTC8Now)', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAuthCustRelationship', @level2type = N'COLUMN', @level2name = N'wUpdDt';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'客人/授權人之間的關係記錄 - 經手人 wUpdBy', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAuthCustRelationship', @level2type = N'COLUMN', @level2name = N'wUpdBy';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'客人/授權人之間的關係記錄 - wStatus (''A''ctivated / ''T''erminated)', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAuthCustRelationship', @level2type = N'COLUMN', @level2name = N'wStatus';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'客人/授權人之間的關係記錄 - wRemark', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAuthCustRelationship', @level2type = N'COLUMN', @level2name = N'wRemark';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'客人/授權人之間的關係記錄 - wRelationshipRID (SELECT RowID FROM dbo.mCRMLookUp AS mclu WHERE  wType = ''RELATIONSHIP'')', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAuthCustRelationship', @level2type = N'COLUMN', @level2name = N'wRelationshipRID';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'客人/授權人之間的關係記錄 - wAuthCustRID2 (RowID from mCustomer/mAgent where wType = ''AUTH'')', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAuthCustRelationship', @level2type = N'COLUMN', @level2name = N'wAuthCustRID2';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'客人/授權人之間的關係記錄 - wAgentCodeIn2', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAuthCustRelationship', @level2type = N'COLUMN', @level2name = N'wAgentCodeIn2';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'客人/授權人之間的關係記錄 - wAuthCustRID1 (RowID from mCustomer/mAgent where wType = ''AUTH'')', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAuthCustRelationship', @level2type = N'COLUMN', @level2name = N'wAuthCustRID1';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'客人/授權人之間的關係記錄 - wAgentCodeIn1', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAuthCustRelationship', @level2type = N'COLUMN', @level2name = N'wAgentCodeIn1';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'客人/授權人之間的關係記錄 - RowID', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAuthCustRelationship', @level2type = N'COLUMN', @level2name = N'RowID';


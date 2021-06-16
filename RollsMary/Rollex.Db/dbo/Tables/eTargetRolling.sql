CREATE TABLE [dbo].[eTargetRolling] (
    [RowID]       BIGINT          NOT NULL,
    [wYearMth]    VARCHAR (6)     NOT NULL,
    [wCompNo]     INT             NOT NULL,
    [wCageCodeIn] VARCHAR (14)    CONSTRAINT [DF_eTargetRolling_wCageCodeIn] DEFAULT ('') NOT NULL,
    [wTargetAmt]  DECIMAL (18, 4) NOT NULL,
    [wStatus]     CHAR (1)        CONSTRAINT [DF_eTargetRolling_wStatus] DEFAULT ('A') NOT NULL,
    [wUpdBy]      BIGINT          CONSTRAINT [DF_eTargetRolling_wUpdBy] DEFAULT ((0)) NOT NULL,
    [wUpdDt]      DATETIME2 (7)   CONSTRAINT [DF_eTargetRolling_wUpdDt] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL
) ON [PRIMARY];




GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'會計總表 - 每月目標轉碼數 wUpdDt', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eTargetRolling', @level2type = N'COLUMN', @level2name = N'wUpdDt';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'會計總表 - 每月目標轉碼數  wUpdBy', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eTargetRolling', @level2type = N'COLUMN', @level2name = N'wUpdBy';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'會計總表 - 每月目標轉碼數 wStatus (''A''/''T'') default ''A''', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eTargetRolling', @level2type = N'COLUMN', @level2name = N'wStatus';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'會計總表 - 每月目標轉碼數 wTargetAmt', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eTargetRolling', @level2type = N'COLUMN', @level2name = N'wTargetAmt';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'會計總表 - 每月目標轉碼數 wCompNo', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eTargetRolling', @level2type = N'COLUMN', @level2name = N'wCompNo';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'會計總表 - 每月目標轉碼數 wYearMth', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eTargetRolling', @level2type = N'COLUMN', @level2name = N'wYearMth';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'會計總表 - 每月目標轉碼數 RowID', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eTargetRolling', @level2type = N'COLUMN', @level2name = N'RowID';


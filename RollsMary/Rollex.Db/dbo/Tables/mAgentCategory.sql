CREATE TABLE [dbo].[mAgentCategory] (
    [RowID]    BIGINT        NOT NULL,
    [wType]    VARCHAR (30)  CONSTRAINT [DF_mAgentCategory_wType] DEFAULT ('') NOT NULL,
    [wValue]   NVARCHAR (30) CONSTRAINT [DF_mAgentCategory_wValue] DEFAULT ('') NOT NULL,
    [wYearMth] VARCHAR (6)   CONSTRAINT [DF_mAgentCategory_wYearMth] DEFAULT ('') NOT NULL,
    [wUpdBy]   BIGINT        CONSTRAINT [DF_mAgentCategory_wUpdBy] DEFAULT ((0)) NOT NULL,
    [wUpdDt]   DATETIME2 (7) CONSTRAINT [DF_mAgentCategory_wUpdDt] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    CONSTRAINT [PI_mAgentCategory01] PRIMARY KEY NONCLUSTERED ([RowID] ASC)
);








GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'用作記錄每月每種戶口類別', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mAgentCategory', @level2type = N'COLUMN', @level2name = N'wType';


GO
CREATE CLUSTERED INDEX [PK_mAgentCategory]
    ON [dbo].[mAgentCategory]([wType] ASC, [wValue] ASC, [wYearMth] ASC);


GO

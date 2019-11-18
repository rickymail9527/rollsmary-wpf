CREATE TABLE [dbo].[eApiReceiveTran] (
    [RowID]        BIGINT        IDENTITY (1, 1) NOT NULL,
    [wCurDateTime] DATETIME2 (7) NOT NULL,
    [wApiName]     VARCHAR (50)  NOT NULL,
    [wCheckKey]    VARCHAR (200) NOT NULL,
    [wGuid]        VARCHAR (30)  NULL,
    CONSTRAINT [PK_eApiReceiveTran] PRIMARY KEY CLUSTERED ([RowID] ASC) ON [PRIMARY]
);






GO



GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'key in api', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eApiReceiveTran', @level2type = N'COLUMN', @level2name = N'wCheckKey';


GO
CREATE UNIQUE NONCLUSTERED INDEX [PI_eApiReceiveTran01]
    ON [dbo].[eApiReceiveTran]([wApiName] ASC, [wCheckKey] ASC)
    ON [PRIMARY];


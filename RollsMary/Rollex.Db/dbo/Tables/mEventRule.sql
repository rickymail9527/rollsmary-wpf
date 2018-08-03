CREATE TABLE [dbo].[mEventRule] (
    [RowID]       BIGINT         NOT NULL,
    [wName]       NVARCHAR (100) NOT NULL,
    [wDesc]       NVARCHAR (500) NOT NULL,
    [wCheckQuery] NVARCHAR (MAX) NOT NULL,
    [wCalQuery]   NVARCHAR (MAX) NOT NULL,
    [wStatus]     CHAR (1)       DEFAULT ('A') NOT NULL,
    [wGiftType]   VARCHAR (10)   NOT NULL,
    PRIMARY KEY CLUSTERED ([RowID] ASC)
);


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'POINTS | ITEM | CASH', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mEventRule', @level2type = N'COLUMN', @level2name = N'wGiftType';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'A | T', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mEventRule', @level2type = N'COLUMN', @level2name = N'wStatus';


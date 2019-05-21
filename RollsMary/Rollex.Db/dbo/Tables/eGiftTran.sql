CREATE TABLE [dbo].[eGiftTran] (
    [RowID]        BIGINT          NOT NULL,
    [wCurDateTime] DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wAgentCodeIn] VARCHAR (14)    NOT NULL,
    [wEventDtlRid] BIGINT          NOT NULL,
    [wGiftType]    VARCHAR (10)    NOT NULL,
    [wGotValue]    NUMERIC (18, 4) DEFAULT ((0)) NOT NULL,
    [wUsedValue]   NUMERIC (18, 4) DEFAULT ((0)) NOT NULL,
    [wGiftRid]     BIGINT          NOT NULL,
    [wStatus]      CHAR (1)        DEFAULT ('O') NOT NULL,
    [wUpdDt]       DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wLastUpdDt]   DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    PRIMARY KEY CLUSTERED ([RowID] ASC)
);


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'POINTS | ITEM | CASH', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eGiftTran', @level2type = N'COLUMN', @level2name = N'wGiftType';


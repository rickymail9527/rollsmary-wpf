CREATE TABLE [dbo].[mGift] (
    [RowID]        BIGINT          NOT NULL,
    [wName]        NVARCHAR (60)   NOT NULL,
    [wCurDateTime] DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wValue]       NUMERIC (18, 4) CONSTRAINT [DF__mGift__wValue__317C2FE4] DEFAULT ((0)) NOT NULL,
    [wGiftType]    VARCHAR (10)    NOT NULL,
    [wRemark]      NVARCHAR (500)  NOT NULL,
    [wStatus]      CHAR (1)        CONSTRAINT [DF_mGift_wStatus] DEFAULT ('A') NOT NULL,
    [wUpdBy]       BIGINT          NOT NULL,
    [wUpdDt]       DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    CONSTRAINT [PK_mGift] PRIMARY KEY CLUSTERED ([RowID] ASC)
);


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'A | T', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mGift', @level2type = N'COLUMN', @level2name = N'wStatus';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'POINTS | ITEM | CASH', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mGift', @level2type = N'COLUMN', @level2name = N'wGiftType';


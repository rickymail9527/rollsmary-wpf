CREATE TABLE [dbo].[eSettleItemDrinkSet] (
    [RowID]            BIGINT          NOT NULL,
    [wCompNo]          INT             NOT NULL,
    [wCurrCode]        VARCHAR (3)     CONSTRAINT [DF_eSettleItemDrinkSet_wCurrCode] DEFAULT ('') NOT NULL,
    [wAgentCodeIn]     VARCHAR (14)    CONSTRAINT [DF_eSettleItemDrinkSet_wAgentCodeIn] DEFAULT ('') NOT NULL,
    [wShareGrp]        NVARCHAR (20)   CONSTRAINT [DF_eSettleItemDrinkSet_wShareGrp] DEFAULT ('') NOT NULL,
    [wDefaultPoint]    DECIMAL (18, 4) NOT NULL,
    [wStatus]          CHAR (1)        CONSTRAINT [DF_eSettleItemDrinkSet_wStatus] DEFAULT ('C') NOT NULL,
    [wIsDivestment]    CHAR (1)        CONSTRAINT [DF_eSettleItemDrinkSet_wIsDivestment] DEFAULT ('N') NOT NULL,
    [wCrtDt]           DATETIME2 (7)   CONSTRAINT [DF_eSettleItemDrinkSet_wCrtDt] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wUpdBy]           BIGINT          NOT NULL,
    [wUpdDt]           DATETIME2 (7)   CONSTRAINT [DF_eSettleItemDrinkSet_wUpdDt] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wTerminationDate] DATETIME2 (7)   NULL,
    [wCageCodeIn]      VARCHAR (14)    CONSTRAINT [DF_eSettleItemDrinkSet_wCageCodeIn] DEFAULT ('') NOT NULL,
    CONSTRAINT [PK_eSettleItemDrinkSet] PRIMARY KEY CLUSTERED ([RowID] ASC) ON [PRIMARY]
);






GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'AgentLevel = 2 ', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eSettleItemDrinkSet', @level2type = N'COLUMN', @level2name = N'wAgentCodeIn';


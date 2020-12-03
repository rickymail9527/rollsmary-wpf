CREATE TABLE [dbo].[eCustWinLossReading] (
    [RowID]                     BIGINT          NOT NULL,
    [wCustWinLossTranRID]       BIGINT          NOT NULL,
    [wSeqNo]                    INT             CONSTRAINT [DF_eCustWinLossDtlReading_wSeqNo] DEFAULT ((0)) NOT NULL,
    [wCurDateTime]              DATETIME2 (7)   NOT NULL,
    [wTableCodeIn]              VARCHAR (14)    NOT NULL,
    [wBanker_NN]                NUMERIC (18, 4) CONSTRAINT [DF_eCustWinLossDtlReading_wBanker_NN] DEFAULT ((0)) NOT NULL,
    [wBanker_Cash]              NUMERIC (18, 4) CONSTRAINT [DF_eCustWinLossDtlReading_wBanker_Cash] DEFAULT ((0)) NOT NULL,
    [wPlayer_NN]                NUMERIC (18, 4) CONSTRAINT [DF_eCustWinLossDtlReading_wPlayer_NN] DEFAULT ((0)) NOT NULL,
    [wPlayer_Cash]              NUMERIC (18, 4) CONSTRAINT [DF_eCustWinLossDtlReading_wPlayer_Cash] DEFAULT ((0)) NOT NULL,
    [wBankerPair_NN]            NUMERIC (18, 4) CONSTRAINT [DF_eCustWinLossDtlReading_wBankerPair_NN] DEFAULT ((0)) NOT NULL,
    [wBankerPair_Cash]          NUMERIC (18, 4) CONSTRAINT [DF_eCustWinLossDtlReading_wBankerPair_Cash] DEFAULT ((0)) NOT NULL,
    [wPlayerPair_NN]            NUMERIC (18, 4) CONSTRAINT [DF_eCustWinLossDtlReading_wPlayerPair_NN] DEFAULT ((0)) NOT NULL,
    [wPlayerPair_Cash]          NUMERIC (18, 4) CONSTRAINT [DF_eCustWinLossDtlReading_wPlayerPair_Cash] DEFAULT ((0)) NOT NULL,
    [wTie_NN]                   NUMERIC (18, 4) CONSTRAINT [DF_eCustWinLossDtlReading_wTie_NN] DEFAULT ((0)) NOT NULL,
    [wTie_Cash]                 NUMERIC (18, 4) CONSTRAINT [DF_eCustWinLossDtlReading_wTie_Cash] DEFAULT ((0)) NOT NULL,
    [wIn_NN]                    NUMERIC (18, 4) CONSTRAINT [DF_eCustWinLossDtlReading_wIn_NN] DEFAULT ((0)) NOT NULL,
    [wIn_Cash]                  NUMERIC (18, 4) CONSTRAINT [DF_eCustWinLossDtlReading_wIn_Cash] DEFAULT ((0)) NOT NULL,
    [wOut_NN]                   NUMERIC (18, 4) CONSTRAINT [DF_eCustWinLossDtlReading_wOut_NN] DEFAULT ((0)) NOT NULL,
    [wOut_Cash]                 NUMERIC (18, 4) CONSTRAINT [DF_eCustWinLossDtlReading_wOut_Cash] DEFAULT ((0)) NOT NULL,
    [wTableAmt_NN]              NUMERIC (18, 4) CONSTRAINT [DF_eCustWinLossDtlReading_wTableAmt_NN] DEFAULT ((0)) NOT NULL,
    [wTableAmt_Cash]            NUMERIC (18, 4) CONSTRAINT [DF_eCustWinLossDtlReading_wTableAmt_Cash] DEFAULT ((0)) NOT NULL,
    [wWinLoss_NN]               NUMERIC (18, 4) CONSTRAINT [DF_eCustWinLossDtlReading_wWinLoss_NN] DEFAULT ((0)) NOT NULL,
    [wWinLoss_Cash]             NUMERIC (18, 4) CONSTRAINT [DF_eCustWinLossDtlReading_wWinLoss_Cash] DEFAULT ((0)) NOT NULL,
    [wRolling_NN]               NUMERIC (18, 4) CONSTRAINT [DF_eCustWinLossDtlReading_wRolling] DEFAULT ((0)) NOT NULL,
    [wRolling_Cash]             NUMERIC (18, 4) CONSTRAINT [DF_eCustWinLossReading_wRolling_Cash] DEFAULT ((0)) NOT NULL,
    [wAmtType]                  VARCHAR (10)    CONSTRAINT [DF_eCustWinLossReading_wAmtType] DEFAULT ('') NOT NULL,
    [wIsCapital]                CHAR (1)        CONSTRAINT [DF_eCustWinLossReading_wIsCapital] DEFAULT ('N') NOT NULL,
    [wStatus]                   VARCHAR (1)     CONSTRAINT [DF_eCustWinLossReading_wStatus] DEFAULT ('') NOT NULL,
    [wCustWinLossRemarkRID]     BIGINT          NULL,
    [wCustWinLossRemarkVoidRID] BIGINT          NULL,
    [wFortuneNum]               INT             CONSTRAINT [DF_eCustWinLossReading_wFortuneNum] DEFAULT ((0)) NOT NULL,
    [wUpdBy]                    BIGINT          CONSTRAINT [DF_eCustWinLossDtlReading_wUpdBy] DEFAULT ((0)) NOT NULL,
    [wUpdDt]                    DATETIME2 (7)   CONSTRAINT [DF_eCustWinLossDtlReading_wUpdDt] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL
);






GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'靴數', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eCustWinLossReading', @level2type = N'COLUMN', @level2name = N'wFortuneNum';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'加彩', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eCustWinLossReading', @level2type = N'COLUMN', @level2name = N'wIsCapital';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'轉碼數 - 現金碼', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eCustWinLossReading', @level2type = N'COLUMN', @level2name = N'wRolling_Cash';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'轉碼數 - 泥碼', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eCustWinLossReading', @level2type = N'COLUMN', @level2name = N'wRolling_NN';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'上下數 - 現金碼', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eCustWinLossReading', @level2type = N'COLUMN', @level2name = N'wWinLoss_Cash';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'上下數 - 泥碼', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eCustWinLossReading', @level2type = N'COLUMN', @level2name = N'wWinLoss_NN';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'枱面數 - 現金碼', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eCustWinLossReading', @level2type = N'COLUMN', @level2name = N'wTableAmt_Cash';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'枱面數 - 泥碼', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eCustWinLossReading', @level2type = N'COLUMN', @level2name = N'wTableAmt_NN';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'Out - 現金碼', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eCustWinLossReading', @level2type = N'COLUMN', @level2name = N'wOut_Cash';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'Out - 泥碼', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eCustWinLossReading', @level2type = N'COLUMN', @level2name = N'wOut_NN';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'In - 現金碼', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eCustWinLossReading', @level2type = N'COLUMN', @level2name = N'wIn_Cash';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'In - 泥碼', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eCustWinLossReading', @level2type = N'COLUMN', @level2name = N'wIn_NN';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'和 - 現金碼', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eCustWinLossReading', @level2type = N'COLUMN', @level2name = N'wTie_Cash';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'和 - 泥碼', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eCustWinLossReading', @level2type = N'COLUMN', @level2name = N'wTie_NN';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'閒對 - 現金碼', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eCustWinLossReading', @level2type = N'COLUMN', @level2name = N'wPlayerPair_Cash';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'閒對 - 泥碼', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eCustWinLossReading', @level2type = N'COLUMN', @level2name = N'wPlayerPair_NN';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'庄對 - 現金碼', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eCustWinLossReading', @level2type = N'COLUMN', @level2name = N'wBankerPair_Cash';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'庄對 - 泥碼', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eCustWinLossReading', @level2type = N'COLUMN', @level2name = N'wBankerPair_NN';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'閒 - 現金碼', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eCustWinLossReading', @level2type = N'COLUMN', @level2name = N'wPlayer_Cash';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'閒 - 泥碼', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eCustWinLossReading', @level2type = N'COLUMN', @level2name = N'wPlayer_NN';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'庄 - 現金碼', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eCustWinLossReading', @level2type = N'COLUMN', @level2name = N'wBanker_Cash';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'庄 - 泥碼', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eCustWinLossReading', @level2type = N'COLUMN', @level2name = N'wBanker_NN';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'枱號', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eCustWinLossReading', @level2type = N'COLUMN', @level2name = N'wTableCodeIn';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'日期', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eCustWinLossReading', @level2type = N'COLUMN', @level2name = N'wCurDateTime';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'局號', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eCustWinLossReading', @level2type = N'COLUMN', @level2name = N'wSeqNo';


GO
CREATE UNIQUE CLUSTERED INDEX [PK__eCustWinLossDtlReading__20160919-102010]
    ON [dbo].[eCustWinLossReading]([wCustWinLossTranRID] ASC, [wSeqNo] ASC);


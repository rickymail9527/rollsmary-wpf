CREATE TABLE [dbo].[eTelebetTran] (
    [RowID]          BIGINT          NOT NULL,
    [wCompNo]        INT             NOT NULL,
    [wCageCodeIn]    VARCHAR (14)    NOT NULL,
    [wDate]          DATE            NOT NULL,
    [wShift]         CHAR (1)        CONSTRAINT [DF_eTelebetTran_wShift] DEFAULT ('4') NOT NULL,
    [wCurDateTime]   DATETIME2 (7)   CONSTRAINT [DF_eTelebetTran_wCurDateTime] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wAgentCodeIn]   VARCHAR (14)    CONSTRAINT [DF_eTelebetTran_wAgentCodeIn] DEFAULT ('') NOT NULL,
    [wCustomerRid]   BIGINT          CONSTRAINT [DF_eTelebetTran_wCustomerRid] DEFAULT ((0)) NOT NULL,
    [wTelbTranVer]   INT             NOT NULL,
    [wRollTranRid]   BIGINT          CONSTRAINT [DF_eTelebetTran_wRollTranRid] DEFAULT ((0)) NOT NULL,
    [wCurrCode]      VARCHAR (3)     CONSTRAINT [DF_eTelebetTran_wCurrCode] DEFAULT ('HKD') NOT NULL,
    [wTotRollingAmt] NUMERIC (18, 4) CONSTRAINT [DF_eTelebetTran_wTotRollingAmt] DEFAULT ((0)) NOT NULL,
    [wTotWinLoss]    NUMERIC (18, 4) CONSTRAINT [DF_eTelebetTran_wTotWinLoss] DEFAULT ((0)) NOT NULL,
    [wStatus]        CHAR (1)        NOT NULL,
    [wSysStage]      CHAR (1)        NOT NULL,
    [wUpdBy]         BIGINT          NOT NULL,
    [wUpdDt]         DATETIME2 (7)   CONSTRAINT [DF_eTelebetTran_wUpdDt] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wSessionID]     BIGINT          CONSTRAINT [DF_eTelebetTran_wSessionID] DEFAULT ((0)) NOT NULL,
    CONSTRAINT [PK_eTelebetTran] PRIMARY KEY CLUSTERED ([RowID] ASC)
);


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'''1:存入未確認 2:Mary確認 3:Call SCM FundIn 4:離場''', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eTelebetTran', @level2type = N'COLUMN', @level2name = N'wSysStage';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'''O=Open C=Close''', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eTelebetTran', @level2type = N'COLUMN', @level2name = N'wStatus';


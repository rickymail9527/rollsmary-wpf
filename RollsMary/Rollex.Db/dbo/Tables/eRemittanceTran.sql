CREATE TABLE [dbo].[eRemittanceTran] (
    [RowID]           BIGINT          IDENTITY (1, 1) NOT NULL,
    [wRefNo]          VARCHAR (20)    CONSTRAINT [DF_eRemittanceTran_wRefNo] DEFAULT ('') NOT NULL,
    [wCompNo]         INT             NOT NULL,
    [wCageCodeIn]     VARCHAR (14)    NOT NULL,
    [wCurDateTime]    DATETIME2 (7)   CONSTRAINT [DF__eRemittan__wCurD__7A92169B] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wDate]           DATE            NOT NULL,
    [wShift]          CHAR (1)        NOT NULL,
    [wAgentCodeIn]    VARCHAR (14)    NOT NULL,
    [wTranType]       CHAR (2)        NULL,
    [wFromCurrCode]   VARCHAR (3)     NOT NULL,
    [wAmount]         NUMERIC (18, 4) NOT NULL,
    [wFromFxRate]     NUMERIC (12, 6) NOT NULL,
    [wFromFxRateDiv]  NUMERIC (12, 6) NOT NULL,
    [wToCurrCode]     VARCHAR (3)     NOT NULL,
    [wHandlingRate]   NUMERIC (18, 4) NULL,
    [wHandlingAmt]    NUMERIC (18, 4) NULL,
    [wTrasferredAmt]  NUMERIC (18, 4) NOT NULL,
    [wSysRemark]      NVARCHAR (500)  CONSTRAINT [DF__eRemittan__wRema__521D3E49] DEFAULT ('') NULL,
    [wPeriodCodeIn]   VARCHAR (14)    NULL,
    [wUpdBy]          BIGINT          NOT NULL,
    [wUpdDt]          DATETIME2 (7)   CONSTRAINT [DF__eRemittan__wUpdD__7B863AD4] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wInputDate]      DATE            NOT NULL,
    [wLocation]       VARCHAR (30)    CONSTRAINT [DF__eRemittan__wLoca__75C66D39] DEFAULT ('') NOT NULL,
    [wStore]          VARCHAR (30)    CONSTRAINT [DF__eRemittan__wStor__76BA9172] DEFAULT ('') NOT NULL,
    [wRemark]         NVARCHAR (1000) CONSTRAINT [DF__eRemittan__wAgen__77AEB5AB] DEFAULT ('') NOT NULL,
    [wIsVoid]         CHAR (1)        CONSTRAINT [DF_eRemittanceTran_wActive] DEFAULT ('N') NOT NULL,
    [wExchangeStatus] CHAR (1)        CONSTRAINT [DF_eRemittanceTran_wExchangeStatus] DEFAULT ('N') NOT NULL,
    [wAuthBy]         BIGINT          NULL,
    [wGuid]           VARCHAR (30)    NULL,
    CONSTRAINT [PK__eRemitta__FFEE74502D97FDCA] PRIMARY KEY NONCLUSTERED ([RowID] ASC)
);


















GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'備註', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eRemittanceTran', @level2type = N'COLUMN', @level2name = N'wRemark';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'內部備註', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eRemittanceTran', @level2type = N'COLUMN', @level2name = N'wSysRemark';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'內部卡', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eRemittanceTran', @level2type = N'COLUMN', @level2name = N'wStore';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'匯款記錄 - 交易編號', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eRemittanceTran', @level2type = N'COLUMN', @level2name = N'wRefNo';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'地區', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eRemittanceTran', @level2type = N'COLUMN', @level2name = N'wLocation';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'''Y''- Active/''N''', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eRemittanceTran', @level2type = N'COLUMN', @level2name = N'wIsVoid';


CREATE TABLE [dbo].[eFBPlayTran] (
    [RowID]                   BIGINT          IDENTITY (1, 1) NOT NULL,
    [wCompNo]                 INT             NOT NULL,
    [wCageCodeIn]             VARCHAR (14)    NOT NULL,
    [wCurDateTime]            DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wDate]                   DATETIME2 (7)   NOT NULL,
    [wShift]                  CHAR (1)        NOT NULL,
    [wPeriodCodeIn]           VARCHAR (14)    NULL,
    [wRefNo]                  VARCHAR (20)    NULL,
    [wSPIOURefNo]             VARCHAR (15)    NULL,
    [wAgentCodeIn]            VARCHAR (14)    NOT NULL,
    [wCustomerRID]            BIGINT          NULL,
    [wCustCName]              NVARCHAR (50)   DEFAULT ('') NULL,
    [wFBPlayType]             VARCHAR (2)     NULL,
    [wStatus]                 CHAR (1)        CONSTRAINT [DF__eFBPlayTr__wStat__27A7E190] DEFAULT ('O') NOT NULL,
    [wStatusSMS]              CHAR (1)        CONSTRAINT [DF__eFBPlayTr__wStat__289C05C9] DEFAULT ('') NOT NULL,
    [wCurrCode]               VARCHAR (3)     NULL,
    [wCapital]                NUMERIC (18, 4) NULL,
    [wRolling]                NUMERIC (18, 4) NULL,
    [wWinLoss]                NUMERIC (18, 4) NULL,
    [wStartDate]              DATE            NULL,
    [wEndDate]                DATE            NULL,
    [wLastSeqNo]              INT             NULL,
    [wUpdBy]                  BIGINT          NOT NULL,
    [wUpdDt]                  DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wCountryCode]            VARCHAR (50)    NULL,
    [wCustExtID]              NVARCHAR (50)   CONSTRAINT [DF_eFBPlayTran_wCustExtID] DEFAULT ('') NULL,
    [wCustExtName]            NVARCHAR (50)   CONSTRAINT [DF_eFBPlayTran_wCustExtName] DEFAULT ('') NULL,
    [wCompCommRate]           NUMERIC (18, 4) CONSTRAINT [DF_eFBPlayTran_wCompCommRate] DEFAULT ((0)) NULL,
    [wCompDrinkRate]          NUMERIC (18, 4) CONSTRAINT [DF_eFBPlayTran_wCompDrinkCommRate] DEFAULT ((0)) NULL,
    [wCompDiscountRebateRate] NUMERIC (18, 4) CONSTRAINT [DF_eFBPlayTran_wCompDiscountRebate] DEFAULT ((0)) NULL,
    [wCapLimit]               CHAR (1)        CONSTRAINT [DF_eFBPlayTran_wCapLimit] DEFAULT ('N') NULL,
    [wGuarantor]              NVARCHAR (50)   NULL,
    [wExchangeStatus]         CHAR (1)        NULL,
    [wCapLimitAmt]            NUMERIC (18, 4) CONSTRAINT [DF_eFBPlayTran_wCapLimitAmt] DEFAULT ((0)) NULL,
    CONSTRAINT [PK_eFBPlayTran] PRIMARY KEY CLUSTERED ([RowID] ASC)
);












CREATE TABLE [dbo].[eCustExternalRoll] (
    [RowID]          BIGINT          NOT NULL,
    [wCompNo]        INT             NOT NULL,
    [wDate]          DATE            NOT NULL,
    [wShift]         CHAR (1)        CONSTRAINT [DF_eCustExternalRoll_wShift] DEFAULT ('4') NOT NULL,
    [wCurDateTime]   DATETIME2 (7)   CONSTRAINT [DF_eCustExternalRoll_wCurDateTime] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wAgentCodeIn]   VARCHAR (14)    CONSTRAINT [DF_eCustExternalRoll_wAgentCodeIn] DEFAULT ('') NOT NULL,
    [wCustomerRid]   BIGINT          CONSTRAINT [DF_eCustExternalRoll_wCustomerRid] DEFAULT ((0)) NOT NULL,
    [wRollTranRid]   BIGINT          CONSTRAINT [DF_eCustExternalRoll_wRollTranRid] DEFAULT ((0)) NOT NULL,
    [wCurrCode]      VARCHAR (3)     CONSTRAINT [DF_eCustExternalRoll_wCurrCode] DEFAULT ('HKD') NOT NULL,
    [wTotRollingAmt] NUMERIC (18, 4) CONSTRAINT [DF_eCustExternalRoll_wTotRollingAmt] DEFAULT ((0)) NOT NULL,
    [wTotWinLoss]    NUMERIC (18, 4) NOT NULL,
    [wStatus]        CHAR (1)        NOT NULL,
    [wSysStage]      CHAR (1)        NOT NULL,
    [wUpdBy]         BIGINT          NOT NULL,
    [wUpdDt]         DATETIME2 (7)   CONSTRAINT [DF_eCustExternalRoll_wUpdDt] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    CONSTRAINT [PK_eCustExternalRoll] PRIMARY KEY CLUSTERED ([RowID] ASC)
);




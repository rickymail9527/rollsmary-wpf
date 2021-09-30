CREATE TABLE [dbo].[eCompWinLossTranDtl] (
    [RowID]             BIGINT          NOT NULL,
    [wCompWLTranRowID]  BIGINT          NOT NULL,
    [wCompName]         NVARCHAR (50)   NOT NULL,
    [wCurDateTime]      DATETIME2 (7)   CONSTRAINT [DF__eCompWinL__wCurD__4BC54675] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wChipType]         VARCHAR (10)    CONSTRAINT [DF__eCompWinL__wChip__4CB96AAE] DEFAULT ('A') NOT NULL,
    [wWinLossAmt]       NUMERIC (18, 4) NOT NULL,
    [wBuyChipAmt]       NUMERIC (18, 4) NOT NULL,
    [wRollingAmt]       NUMERIC (18, 4) NOT NULL,
    [wCasinoWinLossAmt] NUMERIC (18, 4) NOT NULL,
    [wCurrCode]         VARCHAR (3)     CONSTRAINT [DF__eCompWinL__wCurr__4DAD8EE7] DEFAULT ('HKD') NOT NULL,
    [wUpdBy]            BIGINT          NOT NULL,
    [wUpdDt]            DATETIME2 (7)   CONSTRAINT [DF__eCompWinL__wUpdD__4EA1B320] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    CONSTRAINT [PK_eCompWinLossTranDtl] PRIMARY KEY NONCLUSTERED ([RowID] ASC)
);




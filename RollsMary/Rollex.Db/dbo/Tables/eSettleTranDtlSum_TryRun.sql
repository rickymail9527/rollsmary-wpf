CREATE TABLE [dbo].[eSettleTranDtlSum_TryRun] (
    [RowID]               BIGINT          NOT NULL,
    [wSettleTranNo]       VARCHAR (15)    NULL,
    [wAgentCodeIn]        VARCHAR (14)    NULL,
    [wTranType]           VARCHAR (20)    NULL,
    [wSettleCompNo]       INT             NULL,
    [wRollType]           VARCHAR (10)    NULL,
    [wPlayType]           VARCHAR (10)    NULL,
    [wChipCode]           VARCHAR (10)    NULL,
    [wCurrCode]           VARCHAR (3)     NULL,
    [wShowType]           VARCHAR (10)    NULL,
    [wRolling]            NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wRoll__11021155] DEFAULT ((0)) NULL,
    [wComm]               NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wComm__11F6358E] DEFAULT ((0)) NULL,
    [wPoint]              NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wPoin__12EA59C7] DEFAULT ((0)) NULL,
    [wSettleCurrCode]     VARCHAR (3)     NULL,
    [wFxRate]             NUMERIC (12, 6) NULL,
    [wCustType]           CHAR (1)        NULL,
    [wRemark]             NVARCHAR (100)  NULL,
    [wCurDateTime]        DATETIME2 (7)   NULL,
    [wGuid]               VARCHAR (30)    NULL,
    [wRelateSettleTranNo] VARCHAR (15)    NULL,
    [wFxRateType]         CHAR (1)        CONSTRAINT [DF_eSettleTranDtlSum_TryRun_wIsMthInterestRoll] DEFAULT ('M') NULL,
    [wExpense]            NUMERIC (18, 4) NULL,
    [wDrinkGrp]           CHAR (1)        NULL,
    [wProcessType]        VARCHAR (20)    NULL,
    [wRelateKey]          VARCHAR (30)    NULL,
    [wSettleCageCodeIn]   VARCHAR (14)    NULL,
    CONSTRAINT [PK_eSettleTranDtlSum_TryRun] PRIMARY KEY CLUSTERED ([RowID] ASC) ON [PRIMARY]
);































GO


GO


GO


GO
CREATE NONCLUSTERED INDEX [PI_eSettleTranDtlSum_TryRun_01]
    ON [dbo].[eSettleTranDtlSum_TryRun]([wSettleTranNo] ASC, [wAgentCodeIn] ASC);


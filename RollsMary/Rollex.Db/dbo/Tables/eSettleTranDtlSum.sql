CREATE TABLE [dbo].[eSettleTranDtlSum] (
    [RowID]               BIGINT          NOT NULL,
    [wSettleTranNo]       VARCHAR (15)    NOT NULL,
    [wAgentCodeIn]        VARCHAR (14)    NOT NULL,
    [wTranType]           VARCHAR (20)    NULL,
    [wSettleCompNo]       INT             NULL,
    [wRollType]           VARCHAR (10)    NULL,
    [wPlayType]           VARCHAR (10)    NULL,
    [wChipCode]           VARCHAR (10)    NULL,
    [wCurrCode]           VARCHAR (3)     NOT NULL,
    [wShowType]           VARCHAR (10)    NULL,
    [wRolling]            NUMERIC (18, 4) CONSTRAINT [DF_eSettleTranDtlSum_wRolling] DEFAULT ((0)) NOT NULL,
    [wComm]               NUMERIC (18, 4) CONSTRAINT [DF_eSettleTranDtlSum_wComm] DEFAULT ((0)) NOT NULL,
    [wPoint]              NUMERIC (18, 4) CONSTRAINT [DF_eSettleTranDtlSum_wPoint] DEFAULT ((0)) NOT NULL,
    [wSettleCurrCode]     VARCHAR (3)     NULL,
    [wFxRate]             NUMERIC (12, 6) CONSTRAINT [DF__eSettleTr__wFxRa__04EFA97D] DEFAULT ((1)) NOT NULL,
    [wCustType]           CHAR (1)        NULL,
    [wRemark]             NVARCHAR (100)  NULL,
    [wCurDateTime]        DATETIME2 (7)   NULL,
    [wGuid]               VARCHAR (30)    NULL,
    [wRelateSettleTranNo] VARCHAR (15)    NULL,
    [wFxRateType]         CHAR (1)        CONSTRAINT [DF_eSettleTranDtlSum_wIsMthRate] DEFAULT ('M') NULL,
    [wExpense]            NUMERIC (18, 4) NULL,
    [wDrinkGrp]           CHAR (1)        NULL,
    [wProcessType]        VARCHAR (20)    NULL,
    [wRelateKey]          VARCHAR (30)    NULL,
    [wSettleCageCodeIn]   VARCHAR (14)    CONSTRAINT [DF_eSettleTranDtlSum_wSettleCageCodeIn] DEFAULT ('') NOT NULL,
    CONSTRAINT [PK_eSettleTranDtlSum] PRIMARY KEY CLUSTERED ([RowID] ASC) ON [PRIMARY]
);

























GO

GO


GO


GO


GO
CREATE NONCLUSTERED INDEX [PI_eSettleTranDtlSum_01]
    ON [dbo].[eSettleTranDtlSum]([wSettleTranNo] ASC, [wAgentCodeIn] ASC);


GO
CREATE NONCLUSTERED INDEX [PI_eSettleTranDtlSum_03]
    ON [dbo].[eSettleTranDtlSum]([wProcessType] ASC, [wSettleTranNo] ASC, [wAgentCodeIn] ASC, [wGuid] ASC)
    ON [PRIMARY];


GO
CREATE NONCLUSTERED INDEX [PI_eSettleTranDtlSum_02]
    ON [dbo].[eSettleTranDtlSum]([wProcessType] ASC, [wRelateKey] ASC)
    ON [PRIMARY];


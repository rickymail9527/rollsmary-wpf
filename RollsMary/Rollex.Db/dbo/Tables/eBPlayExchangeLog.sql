CREATE TABLE [dbo].[eBPlayExchangeLog] (
    [RowID]        BIGINT          IDENTITY (1, 1) NOT NULL,
    [wBPlayRefNo]  VARCHAR (20)    NOT NULL,
    [wSeqNo]       INT             NOT NULL,
    [wTranType]    VARCHAR (2)     NULL,
    [wAgentCodeIn] VARCHAR (14)    NULL,
    [wCashChip]    NUMERIC (18, 4) NULL,
    [wRemark]      NVARCHAR (1000) NULL,
    [wAgentCode]   NVARCHAR (20)   NULL,
    [wCName]       NVARCHAR (30)   NULL,
    [wGuidGen]     VARCHAR (30)    CONSTRAINT [DF__eBPlayExc__wGuid__4CC05EF3] DEFAULT ('') NULL,
    [wGuidVoid]    VARCHAR (30)    NULL,
    [wStatus]      CHAR (1)        CONSTRAINT [DF__eBPlayExc__wStat__4DB4832C] DEFAULT ('A') NOT NULL,
    [wCurrCode]    VARCHAR (3)     NULL,
    [wRequestLog]  NVARCHAR (MAX)  NULL,
    CONSTRAINT [PK_eBPlayExchangeLog] PRIMARY KEY CLUSTERED ([RowID] ASC) ON [PRIMARY]
) TEXTIMAGE_ON [PRIMARY];


















GO
CREATE NONCLUSTERED INDEX [PI_eBPlayExchangeLog01]
    ON [dbo].[eBPlayExchangeLog]([wBPlayRefNo] ASC, [wSeqNo] ASC, [wStatus] ASC);


GO
CREATE NONCLUSTERED INDEX [PI_eBPlayExchangeLog02]
    ON [dbo].[eBPlayExchangeLog]([wAgentCodeIn] ASC, [wGuidGen] ASC)
    INCLUDE([wBPlayRefNo])
    ON [PRIMARY];


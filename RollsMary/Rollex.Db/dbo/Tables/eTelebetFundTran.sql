CREATE TABLE [dbo].[eTelebetFundTran] (
    [RowID]           BIGINT          IDENTITY (1, 1) NOT NULL,
    [wType]           VARCHAR (20)    NOT NULL,
    [wActionType]     VARCHAR (20)    NOT NULL,
    [wCurDateTime]    DATETIME2 (7)   NOT NULL,
    [wCustomerRid]    BIGINT          NOT NULL,
    [wCurrCode]       VARCHAR (3)     NOT NULL,
    [wAmount]         NUMERIC (18, 4) NOT NULL,
    [wTotSetAmt]      NUMERIC (18, 4) NOT NULL,
    [wCompanyCode]    VARCHAR (20)    NULL,
    [wSessionID]      BIGINT          NULL,
    [wTranNo]         BIGINT          NULL,
    [wRemark]         NVARCHAR (300)  NULL,
    [wUpdDt]          DATETIME2 (7)   NOT NULL,
    [wTelbBPlayRatio] NUMERIC (18, 4) DEFAULT ((0)) NOT NULL,
    [wRollingAmt]     NUMERIC (18, 4) CONSTRAINT [DF_eTelebetFundTran_wTelbBPlayRatio1] DEFAULT ((0)) NOT NULL,
    CONSTRAINT [PK_eTelebetFundTran] PRIMARY KEY CLUSTERED ([RowID] ASC) ON [PRIMARY]
);


















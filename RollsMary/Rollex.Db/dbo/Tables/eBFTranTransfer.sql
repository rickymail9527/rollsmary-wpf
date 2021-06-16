CREATE TABLE [dbo].[eBFTranTransfer] (
    [RowID]          BIGINT          NOT NULL,
    [wGuid]          VARCHAR (30)    NULL,
    [wLocation]      VARCHAR (50)    CONSTRAINT [DF__eBFTranTr__wLoca__2E54DF1F] DEFAULT ('') NULL,
    [wLocationGrp]   VARCHAR (15)    NULL,
    [wFrAgentCodeIn] VARCHAR (14)    CONSTRAINT [DF__eBFTranTr__wFrAg__2F490358] DEFAULT ('') NOT NULL,
    [wToAgentCodeIn] VARCHAR (14)    CONSTRAINT [DF__eBFTranTr__wToAg__303D2791] DEFAULT ('') NOT NULL,
    [wTotalAmt]      NUMERIC (18, 4) CONSTRAINT [DF__eBFTranTr__wTota__31314BCA] DEFAULT ((0)) NULL,
    [wPeriodCodeIn]  VARCHAR (14)    NOT NULL,
    [wCurrCode]      VARCHAR (3)     CONSTRAINT [DF__eBFTranTr__wCurr__32257003] DEFAULT ('') NULL,
    [wIsShare]       BIT             CONSTRAINT [DF__eBFTranTr__wIsSh__3319943C] DEFAULT ((0)) NULL,
    [wPointType]     VARCHAR (20)    NULL,
    [wRemark]        NVARCHAR (150)  NULL,
    [wCurDateTime]   DATETIME2 (7)   CONSTRAINT [DF__eBFTranTr__wCurD__340DB875] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wUpdBy]         BIGINT          NULL,
    [wUpdDt]         DATETIME2 (7)   CONSTRAINT [DF__eBFTranTr__wUpdD__3501DCAE] DEFAULT ([dbo].[fnUTC8Now]()) NULL
);



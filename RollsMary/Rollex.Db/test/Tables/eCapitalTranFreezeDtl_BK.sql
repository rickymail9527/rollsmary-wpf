CREATE TABLE [test].[eCapitalTranFreezeDtl_BK] (
    [RowID]           BIGINT          IDENTITY (1, 1) NOT NULL,
    [wAgentCodeIn]    VARCHAR (14)    NOT NULL,
    [wIOUAgentCodeIn] VARCHAR (14)    NOT NULL,
    [wIOURid]         BIGINT          NOT NULL,
    [wIOUType]        VARCHAR (10)    NOT NULL,
    [wIOURefNo]       VARCHAR (15)    NOT NULL,
    [wStartDate]      DATE            NULL,
    [wFreezeAmt]      NUMERIC (18, 6) CONSTRAINT [DF__eCapitalT__wFree__3CE22A41] DEFAULT ((0)) NULL,
    [wSettleAmt]      NUMERIC (18, 6) CONSTRAINT [DF__eCapitalT__wSett__3DD64E7A] DEFAULT ((0)) NULL,
    [wEndDate]        DATE            NULL,
    [wCurrCode]       VARCHAR (3)     NULL,
    [wFxRate]         NUMERIC (12, 6) NULL,
    [wFreezeAmtHKD]   NUMERIC (18, 4) NULL,
    [wSettleAmtHKD]   NUMERIC (18, 4) NULL,
    [wOrgDate]        DATE            NULL,
    CONSTRAINT [eCapitalTranFreezeDtl_BK_pk] PRIMARY KEY CLUSTERED ([RowID] ASC)
);


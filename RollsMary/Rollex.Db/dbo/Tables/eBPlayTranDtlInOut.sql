CREATE TABLE [dbo].[eBPlayTranDtlInOut] (
    [RowID]                     BIGINT          IDENTITY (1, 1) NOT NULL,
    [wBPlayTranDtlRID]          BIGINT          NULL,
    [wCurDateTime]              DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wInOutType]                VARCHAR (5)     NOT NULL,
    [wAmount]                   NUMERIC (18, 4) CONSTRAINT [DF_eBPlayTranDtlInOut_wAmount] DEFAULT ((0)) NOT NULL,
    [wCustFxRate]               NUMERIC (12, 6) CONSTRAINT [DF_eBPlayTranDtlInOut_wCustFxRate] DEFAULT ((1)) NULL,
    [wCustFxRateDiv]            NUMERIC (12, 6) CONSTRAINT [DF_eBPlayTranDtlInOut_wCustFxRateDiv] DEFAULT ((1)) NULL,
    [wCustToCompFxRate]         NUMERIC (12, 6) CONSTRAINT [DF_eBPlayTranDtlInOut_wCustToCompFxRate] DEFAULT ((1)) NULL,
    [wCustToCompFxRateDiv]      NUMERIC (12, 6) CONSTRAINT [DF_eBPlayTranDtlInOut_wCustToCompFxRateDiv] DEFAULT ((1)) NULL,
    [wRemark]                   NVARCHAR (500)  NULL,
    [wUpdBy]                    BIGINT          NOT NULL,
    [wUpdDt]                    DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wCustomerRID]              BIGINT          NULL,
    [wCustExtID]                NVARCHAR (30)   NULL,
    [wCustExtName]              NVARCHAR (50)   NULL,
    [wRefNo]                    VARCHAR (20)    CONSTRAINT [DF_eBPlayTranDtlInOut_wForeignTourNo] DEFAULT ('') NOT NULL,
    [wCustName]                 NVARCHAR (50)   NULL,
    [wCustToBPlaySiteFxRate]    NUMERIC (12, 6) CONSTRAINT [DF_eBPlayTranDtlInOut_wCustToForeignSiteFxRate] DEFAULT ((1)) NULL,
    [wCustToBPlaySiteFxRateDiv] NUMERIC (12, 6) CONSTRAINT [DF_eBPlayTranDtlInOut_wCustToForeignSiteFxRateDiv] DEFAULT ((1)) NULL,
    [wExpType]                  VARCHAR (5)     NULL,
    CONSTRAINT [PK_eBPlayTranDtlInOut] PRIMARY KEY CLUSTERED ([RowID] ASC)
);








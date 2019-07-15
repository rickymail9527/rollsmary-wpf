CREATE TABLE [dbo].[eFBPlayTranDtlInOut] (
    [RowID]                      BIGINT          IDENTITY (1, 1) NOT NULL,
    [wFBPlayTranDtlRID]          BIGINT          NULL,
    [wCurDateTime]               DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wInOutType]                 VARCHAR (5)     NOT NULL,
    [wAmount]                    NUMERIC (18, 4) CONSTRAINT [DF_eFBPlayTranDtlInOut_wAmount] DEFAULT ((0)) NOT NULL,
    [wCustFxRate]                NUMERIC (12, 6) CONSTRAINT [DF_eFBPlayTranDtlInOut_wCustFxRate] DEFAULT ((1)) NULL,
    [wCustFxRateDiv]             NUMERIC (12, 6) CONSTRAINT [DF_eFBPlayTranDtlInOut_wCustFxRateDiv] DEFAULT ((1)) NULL,
    [wCustToCompFxRate]          NUMERIC (12, 6) CONSTRAINT [DF_eFBPlayTranDtlInOut_wCustToCompFxRate] DEFAULT ((1)) NULL,
    [wCustToCompFxRateDiv]       NUMERIC (12, 6) CONSTRAINT [DF_eFBPlayTranDtlInOut_wCustToCompFxRateDiv] DEFAULT ((1)) NULL,
    [wRemark]                    NVARCHAR (500)  NULL,
    [wUpdBy]                     BIGINT          NOT NULL,
    [wUpdDt]                     DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wCustomerRID]               BIGINT          NULL,
    [wCustExtID]                 NVARCHAR (25)   NULL,
    [wCustExtName]               NVARCHAR (50)   NULL,
    [wRefNo]                     VARCHAR (20)    CONSTRAINT [DF_eFBPlayTranDtlInOut_wForeignTourNo] DEFAULT ('') NOT NULL,
    [wCustName]                  NVARCHAR (50)   NULL,
    [wCustToFBPlaySiteFxRate]    NUMERIC (12, 6) CONSTRAINT [DF_eFBPlayTranDtlInOut_wCustToForeignSiteFxRate] DEFAULT ((1)) NULL,
    [wCustToFBPlaySiteFxRateDiv] NUMERIC (12, 6) CONSTRAINT [DF_eFBPlayTranDtlInOut_wCustToForeignSiteFxRateDiv] DEFAULT ((1)) NULL,
    [wExpType]                   VARCHAR (5)     NULL,
    CONSTRAINT [PK_eFBPlayTranDtlInOut] PRIMARY KEY CLUSTERED ([RowID] ASC)
);








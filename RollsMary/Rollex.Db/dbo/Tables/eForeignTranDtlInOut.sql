CREATE TABLE [dbo].[eForeignTranDtlInOut] (
    [RowID]                       BIGINT          IDENTITY (1, 1) NOT NULL,
    [wForeignTranDtlRID]          BIGINT          NULL,
    [wCurDateTime]                DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wInOutType]                  VARCHAR (5)     NOT NULL,
    [wAmount]                     NUMERIC (18, 4) DEFAULT ((0)) NOT NULL,
    [wCustFxRate]                 NUMERIC (12, 6) CONSTRAINT [DF__eForeignT__wCust__6B99EBCE] DEFAULT ((1)) NULL,
    [wCustFxRateDiv]              NUMERIC (12, 6) CONSTRAINT [DF__eForeignT__wCust__6C8E1007] DEFAULT ((1)) NULL,
    [wCustToCompFxRate]           NUMERIC (12, 6) CONSTRAINT [DF__eForeignT__wCust__6D823440] DEFAULT ((1)) NULL,
    [wCustToCompFxRateDiv]        NUMERIC (12, 6) CONSTRAINT [DF__eForeignT__wCust__6E765879] DEFAULT ((1)) NULL,
    [wRemark]                     NVARCHAR (500)  NULL,
    [wUpdBy]                      BIGINT          NOT NULL,
    [wUpdDt]                      DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wCustomerRID]                BIGINT          NULL,
    [wCustExtID]                  NVARCHAR (25)   NULL,
    [wCustExtName]                NVARCHAR (50)   NULL,
    [wForeignTourNo]              VARCHAR (20)    CONSTRAINT [DF__eForeignT__wFore__2A5A3109] DEFAULT ('') NOT NULL,
    [wCustName]                   NVARCHAR (50)   NULL,
    [wCustToForeignSiteFxRate]    NUMERIC (12, 6) CONSTRAINT [DF_eForeignTranDtlInOut_wCustToForeignSiteFxRate] DEFAULT ((1)) NULL,
    [wCustToForeignSiteFxRateDiv] NUMERIC (12, 6) CONSTRAINT [DF_eForeignTranDtlInOut_wCustToForeignSiteFxRateDiv] DEFAULT ((1)) NULL,
    [wExpType]                    VARCHAR (5)     NULL,
    CONSTRAINT [PK_eForeignTranDtlInOut] PRIMARY KEY CLUSTERED ([RowID] ASC) WITH (DATA_COMPRESSION = PAGE)
);
















GO

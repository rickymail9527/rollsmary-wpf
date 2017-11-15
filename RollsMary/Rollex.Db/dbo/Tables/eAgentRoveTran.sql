CREATE TABLE [dbo].[eAgentRoveTran] (
    [RowID]                   BIGINT          IDENTITY (1, 1) NOT NULL,
    [wCompNo]                 INT             NOT NULL,
    [wCustomerRID]            BIGINT          NULL,
    [wCurDateTime]            DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    [wAgentCodeIn]            VARCHAR (14)    NULL,
    [wSalesOfNNChips]         NUMERIC (18, 4) NULL,
    [wFrontMoneyDeposit]      NUMERIC (18, 4) NULL,
    [wRepayment]              NUMERIC (18, 4) NULL,
    [wOtherInflow]            NUMERIC (18, 4) NULL,
    [wOtherInflowDesc]        NVARCHAR (200)  NULL,
    [wRedemptionOfNNChips]    NUMERIC (18, 4) NULL,
    [wFrontMoneyWithdrawal]   NUMERIC (18, 4) NULL,
    [wGrantingOfGamingCredit] NUMERIC (18, 4) NULL,
    [wTableVerifiedWinnings]  NUMERIC (18, 4) NULL,
    [wOtherOutflow]           NUMERIC (18, 4) NULL,
    [wOtherOutflowDesc]       NVARCHAR (200)  NULL,
    [wRemark]                 NVARCHAR (200)  NULL,
    [wVouNo]                  NVARCHAR (20)   NULL,
    [wPayeeOnCheque]          NVARCHAR (20)   NULL,
    [wStatus]                 CHAR (1)        NOT NULL,
    [wUpdBy]                  BIGINT          NULL,
    [wUpdDt]                  DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    [wAuthBy]                 BIGINT          NULL,
    CONSTRAINT [PK_eAgentRoveTran] PRIMARY KEY CLUSTERED ([RowID] ASC)
);










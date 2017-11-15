CREATE TABLE [dbo].[eOperateTranSectionTemp] (
    [RowID]                  BIGINT          IDENTITY (1, 1) NOT NULL,
    [wOperateTranDtlRID]     BIGINT          NOT NULL,
    [wCompNo]                INT             NULL,
    [wXMLOperateTranCompLst] XML             NULL,
    [wCurrentSectionNo]      INT             NULL,
    [wCurrentSectionRolling] NUMERIC (18, 4) NULL,
    [wCurrentSectionWinLoss] NUMERIC (18, 4) NULL,
    [wNextCapitalTemp]       NUMERIC (18, 4) NULL,
    [wNextCapitalTempRemark] NVARCHAR (200)  NULL,
    [wNextOnTableCapitalAmt] NUMERIC (18, 4) NULL,
    [wGunterPassword]        VARCHAR (30)    NULL,
    [wDefaultMainCompNo]     INT             NULL,
    [wSettleShift]           CHAR (1)        NULL,
    [wUpdBy]                 BIGINT          NULL,
    [wCurrentSectionRemark]  NVARCHAR (2000) NULL,
    [wNextRemark]            NVARCHAR (2000) NULL,
    [wIntroduceRemark]       NVARCHAR (2000) NULL,
    [wStatusPlace]           VARCHAR (5)     NULL,
    [wUpdDt]                 DATETIME2 (7)   NULL,
    [wOperateTranCompChgLst] VARCHAR (300)   NULL,
    [wOpenAmountStr]         NVARCHAR (1000) NULL,
    CONSTRAINT [PK_eOperateTranSectionTemp] PRIMARY KEY CLUSTERED ([RowID] ASC)
);




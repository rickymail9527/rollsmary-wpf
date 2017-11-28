CREATE TABLE [dbo].[eOperateTranDtlSection] (
    [RowID]              BIGINT          IDENTITY (1, 1) NOT NULL,
    [wOperateTranRID]    BIGINT          NOT NULL,
    [wOperateTranDtlRID] BIGINT          NOT NULL,
    [wSectionNo]         INT             NULL,
    [wCurDateTime]       DATETIME2 (7)   NOT NULL,
    [wCapital]           NUMERIC (18, 4) NOT NULL,
    [wRolling]           NUMERIC (18, 4) NOT NULL,
    [wWinLoss]           NUMERIC (18, 4) NOT NULL,
    [wAmount]            NUMERIC (18, 4) NOT NULL,
    [wOpenBalance]       NUMERIC (18, 4) NULL,
    [wOnTableCapitalAmt] NUMERIC (18, 4) NULL,
    [wMutiplyPercentage] NUMERIC (18, 4) NOT NULL,
    [wCapitalTempSMSStr] VARCHAR (100)   NULL,
    [wUpdBy]             BIGINT          NOT NULL,
    [wUpdDt]             DATETIME2 (7)   NOT NULL,
    [wRemark]            NVARCHAR (1000) NULL,
    [wGunterPassword]    VARCHAR (30)    NULL,
    [wIntroduceRemark]   NVARCHAR (1000) NULL,
    [wStatusSMS]         VARCHAR (5)     CONSTRAINT [DF_eOperateTranDtlSection_wStatusSMS] DEFAULT ('0') NOT NULL,
    [wOpenAmountStr]     NVARCHAR (1000) NULL,
    CONSTRAINT [PK_eOperateTranDtlSection] PRIMARY KEY CLUSTERED ([RowID] ASC)
);






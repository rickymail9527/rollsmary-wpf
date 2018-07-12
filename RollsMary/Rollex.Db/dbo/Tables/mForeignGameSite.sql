CREATE TABLE [dbo].[mForeignGameSite] (
    [RowID]               BIGINT          NOT NULL,
    [wGameSiteCode]       VARCHAR (30)    NULL,
    [wCurrCode]           VARCHAR (3)     NULL,
    [wMinBet]             NUMERIC (18, 4) CONSTRAINT [DF__mForeignG__wMinB__311B71DA] DEFAULT ((0)) NULL,
    [wMaxBet]             NUMERIC (18, 4) CONSTRAINT [DF__mForeignG__wMaxB__30274DA1] DEFAULT ((0)) NULL,
    [wRemark]             NVARCHAR (50)   NULL,
    [wStatus]             CHAR (1)        NULL,
    [wCreateDateTime]     DATETIME2 (7)   NULL,
    [wTerminatedDateTime] DATETIME2 (7)   NULL,
    [wUpdBy]              BIGINT          NULL,
    [wUpdDt]              DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    [wCapitalFxRate]      NUMERIC (12, 6) CONSTRAINT [DF__mForeignG__wCapi__7858C121] DEFAULT ((1)) NOT NULL,
    [wCapitalFxRateDiv]   NUMERIC (12, 6) CONSTRAINT [DF__mForeignG__wCapi__794CE55A] DEFAULT ((1)) NOT NULL,
    [wCustFxRate]         NUMERIC (12, 6) CONSTRAINT [DF__mForeignG__wCust__2219F0C3] DEFAULT ((0)) NOT NULL,
    [wCustFxRateDiv]      NUMERIC (12, 6) CONSTRAINT [DF__mForeignG__wCust__230E14FC] DEFAULT ((0)) NOT NULL,
    CONSTRAINT [PK_mForeignGameSite] PRIMARY KEY CLUSTERED ([RowID] ASC)
);
















GO

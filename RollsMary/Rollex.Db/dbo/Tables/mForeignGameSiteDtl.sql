CREATE TABLE [dbo].[mForeignGameSiteDtl] (
    [RowID]                       BIGINT          IDENTITY (1, 1) NOT NULL,
    [wForeignGameSiteRID]         BIGINT          NOT NULL,
    [wType]                       VARCHAR (15)    NOT NULL,
    [wValueFrom]                  NUMERIC (18, 4) CONSTRAINT [DF__mForeignG__wValu__3303BA4C] DEFAULT ((0)) NULL,
    [wValueTo]                    NUMERIC (18, 4) CONSTRAINT [DF__mForeignG__wValu__33F7DE85] DEFAULT ((0)) NULL,
    [wCommRate_Cash]              NUMERIC (18, 4) CONSTRAINT [DF__mForeignG__wComm__34EC02BE] DEFAULT ((0)) NULL,
    [wDrinkRate_Cash]             NUMERIC (18, 4) CONSTRAINT [DF__mForeignG__wDrin__37C86F69] DEFAULT ((0)) NULL,
    [wCommRate_IOU]               NUMERIC (18, 4) CONSTRAINT [DF__mForeignG__wComm__36D44B30] DEFAULT ((0)) NULL,
    [wDrinkRate_IOU]              NUMERIC (18, 4) CONSTRAINT [DF__mForeignG__wDrin__35E026F7] DEFAULT ((0)) NULL,
    [wExtraCommRate]              NUMERIC (18, 4) CONSTRAINT [DF__mForeignG__wExtr__39B0B7DB] DEFAULT ((0)) NULL,
    [wExtraCond_RollTimesCheckIn] NUMERIC (18, 4) CONSTRAINT [DF__mForeignG__wExtr__38BC93A2] DEFAULT ((0)) NULL,
    [wTotalLossFrom]              NUMERIC (18, 4) CONSTRAINT [DF__mForeignG__wTota__3B99004D] DEFAULT ((0)) NULL,
    [wTotalLossTo]                NUMERIC (18, 4) CONSTRAINT [DF__mForeignG__wTota__3D8148BF] DEFAULT ((0)) NULL,
    [wDiscountRebateRate]         NUMERIC (18, 4) CONSTRAINT [DF__mForeignG__wDisc__3E756CF8] DEFAULT ((0)) NULL,
    [wExtraDiscountRebateRate]    NUMERIC (18, 4) CONSTRAINT [DF__mForeignG__wExtr__405DB56A] DEFAULT ((0)) NULL,
    [wExtraCond_CreditDay]        INT             CONSTRAINT [DF__mForeignG__wExtr__4245FDDC] DEFAULT ((0)) NULL,
    [wExtraCond_TotalLossFrom]    NUMERIC (18, 4) CONSTRAINT [DF__mForeignG__wExtr__4151D9A3] DEFAULT ((0)) NULL,
    [wExtraCond_TotalLossTo]      NUMERIC (18, 4) CONSTRAINT [DF__mForeignG__wExtr__3F699131] DEFAULT ((0)) NULL,
    [wRemark]                     NVARCHAR (500)  NULL,
    [wCreateDateTime]             DATETIME2 (7)   NULL,
    [wTerminatedDateTime]         DATETIME2 (7)   NULL,
    [wUpdBy]                      BIGINT          NOT NULL,
    [wUpdDt]                      DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wStatus]                     CHAR (1)        NOT NULL,
    [wCapitalFxRate]              NUMERIC (12, 6) CONSTRAINT [DF__mForeignG__wCapi__3C8D2486] DEFAULT ((1)) NOT NULL,
    [wCapitalFxRateDiv]           NUMERIC (12, 6) CONSTRAINT [DF__mForeignG__wCapi__3AA4DC14] DEFAULT ((1)) NOT NULL,
    CONSTRAINT [PK_mForeignGameSiteDtl] PRIMARY KEY CLUSTERED ([RowID] ASC)
);












GO

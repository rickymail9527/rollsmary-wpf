CREATE TABLE [dbo].[mLicense] (
    [RowID]        BIGINT        IDENTITY (1, 1) NOT NULL,
    [wCompNo]      INT           NOT NULL,
    [wLineGrp]     NVARCHAR (10) CONSTRAINT [DF__mLicense__wLineGrp] DEFAULT ('') NULL,
    [wIP]          VARCHAR (23)  NULL,
    [wMacAddr]     VARCHAR (50)  CONSTRAINT [DF__mLicense__wMacAd__470AB2F9] DEFAULT ('') NOT NULL,
    [wExpiryDt]    DATETIME2 (6) NULL,
    [wStatus]      CHAR (1)      CONSTRAINT [DF__mLicense__wStatu__45226A87] DEFAULT ('A') NOT NULL,
    [wUpdBy]       BIGINT        CONSTRAINT [DF__mLicense__wUpdBy__46168EC0] DEFAULT ((0)) NOT NULL,
    [wUpdDt]       DATETIME2 (7) CONSTRAINT [DF__mLicense__wUpdDt__2512604C] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wMachineName] NVARCHAR (50) NULL,
    [wMachineCode] NVARCHAR (50) NULL,
    CONSTRAINT [mLicense_pk] PRIMARY KEY CLUSTERED ([RowID] ASC)
);












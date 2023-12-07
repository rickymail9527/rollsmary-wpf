CREATE TABLE [dbo].[mBPlaySet] (
    [RowID]            BIGINT          IDENTITY (1, 1) NOT NULL,
    [wCompNo]          INT             NOT NULL,
    [wCapitalType]     VARCHAR (15)    NOT NULL,
    [wCustType]        CHAR (1)        NOT NULL,
    [wAgentRatio]      NUMERIC (18, 4) CONSTRAINT [DF_mBPlaySet_wAgentRatio] DEFAULT ((0)) NOT NULL,
    [wShareRatio]      NUMERIC (18, 4) CONSTRAINT [DF_mBPlaySet_wShareRatio] DEFAULT ((0)) NOT NULL,
    [wCommRate]        NUMERIC (18, 4) CONSTRAINT [DF_mBPlaySet_wCommRate] DEFAULT ((0)) NOT NULL,
    [wEffectDate]      DATETIME2 (7)   NOT NULL,
    [wExpireDate]      DATETIME2 (7)   NULL,
    [wUpdBy]           BIGINT          NOT NULL,
    [wUpdDt]           DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wForeignType]     CHAR (1)        NULL,
    [wForeignCommRate] NUMERIC (18, 4) CONSTRAINT [DF_mBPlaySet_wForeignCommRate] DEFAULT ((0)) NULL,
    [wPlayType]        VARCHAR (10)    NULL,
    [wChipCode]        VARCHAR (10)    NULL,
    [wCurrCode]        VARCHAR (3)     NULL,
    [wConsumeRate]     NUMERIC (18, 4) NULL,
    CONSTRAINT [PK_mBPlaySet] PRIMARY KEY CLUSTERED ([RowID] ASC)
);










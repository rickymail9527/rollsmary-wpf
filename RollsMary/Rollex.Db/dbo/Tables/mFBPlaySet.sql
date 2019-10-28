CREATE TABLE [dbo].[mFBPlaySet] (
    [RowID]        BIGINT          IDENTITY (1, 1) NOT NULL,
    [wCompNo]      INT             NOT NULL,
    [wCapitalType] VARCHAR (15)    NOT NULL,
    [wCustType]    CHAR (1)        NOT NULL,
    [wAgentRatio]  NUMERIC (18, 4) CONSTRAINT [DF_mFBPlaySet_wAgentRatio] DEFAULT ((0)) NOT NULL,
    [wShareRatio]  NUMERIC (18, 4) CONSTRAINT [DF_mFBPlaySet_wShareRatio] DEFAULT ((0)) NOT NULL,
    [wCommRate]    NUMERIC (18, 4) CONSTRAINT [DF_mFBPlaySet_wCommRate] DEFAULT ((0)) NOT NULL,
    [wEffectDate]  DATETIME2 (7)   NOT NULL,
    [wExpireDate]  DATETIME2 (7)   NULL,
    [wUpdBy]       BIGINT          NOT NULL,
    [wUpdDt]       DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    CONSTRAINT [PK_mFBPlaySet] PRIMARY KEY CLUSTERED ([RowID] ASC)
);








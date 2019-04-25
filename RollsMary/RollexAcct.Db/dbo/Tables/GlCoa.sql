CREATE TABLE [dbo].[GlCoa] (
    [RowID]           BIGINT        IDENTITY (1, 1) NOT NULL,
    [wAcctCode]       VARCHAR (25)  NOT NULL,
    [wParentAcctCode] VARCHAR (25)  NOT NULL,
    [wLevel]          INT           NULL,
    [wAcctGrp]        VARCHAR (10)  NULL,
    [wBankAcct]       INT           NULL,
    [wAcctNo]         VARCHAR (25)  NULL,
    [wAcctName]       NVARCHAR (50) NULL,
    [wHidden]         INT           NULL,
    [wAcctType]       VARCHAR (10)  NULL,
    [wRepType]        VARCHAR (10)  NULL,
    [wNormBal]        CHAR (1)      NULL,
    [wTotalLvl]       INT           NULL,
    [wExtraLine]      INT           NULL,
    [wSplAcct]        INT           NULL,
    [wSysFlag]        VARCHAR (1)   NULL,
    [wCurrCode]       VARCHAR (5)   NULL,
    [wUpdBy]          BIGINT        NULL,
    [wUpdDt]          DATETIME      NULL,
    [wEffectYearMth]  VARCHAR (6)   NULL,
    [wExpireYearMth]  VARCHAR (6)   NULL,
    [wAcctEName]      NVARCHAR (50) NULL,
    CONSTRAINT [PK_GlCoa_1] PRIMARY KEY CLUSTERED ([RowID] ASC)
);




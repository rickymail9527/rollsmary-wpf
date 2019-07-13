CREATE TABLE [dbo].[mAgentPhoto] (
    [RowID]        BIGINT          NOT NULL,
    [wCompNo]      INT             CONSTRAINT [DF__mAgentPho__wComp__395884C4] DEFAULT ((0)) NOT NULL,
    [wCageCodeIn]  VARCHAR (14)    CONSTRAINT [DF__mAgentPho__wCage__3A4CA8FD] DEFAULT ('') NOT NULL,
    [wAgentCodeIn] VARCHAR (14)    CONSTRAINT [DF__mAgentPho__wAgen__3B40CD36] DEFAULT ('') NOT NULL,
    [wPhoto]       VARBINARY (MAX) NULL,
    [wIDCopy]      VARBINARY (MAX) NULL,
    [wPassport]    VARBINARY (MAX) NULL,
    [wAppForm]     VARBINARY (MAX) NULL,
    [wSignature]   VARBINARY (MAX) NULL,
    [wUpdBy]       BIGINT          NULL,
    [wUpdDt]       DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    [wPhotoDt]     DATETIME2 (7)   NULL,
    [wIDCopyDt]    DATETIME2 (7)   NULL,
    [wPassportDt]  DATETIME2 (7)   NULL,
    [wAppFormDt]   DATETIME2 (7)   NULL,
    [wSignatureDt] DATETIME2 (7)   NULL,
    CONSTRAINT [PK__mAgentPhoto__3864608B] PRIMARY KEY CLUSTERED ([RowID] ASC)
);












GO

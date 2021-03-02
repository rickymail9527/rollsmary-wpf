CREATE TABLE [dbo].[eFBPlayTranAgent] (
    [RowID]            BIGINT          IDENTITY (1, 1) NOT NULL,
    [wFBPlayTranRID]   BIGINT          NOT NULL,
    [wAgentCodeIn]     VARCHAR (14)    NULL,
    [wParticipantName] NVARCHAR (40)   NULL,
    [wParticipantType] VARCHAR (15)    NOT NULL,
    [wRatio]           NUMERIC (18, 4) DEFAULT ((0)) NOT NULL,
    [wCommRate]        NUMERIC (18, 4) DEFAULT ((0)) NOT NULL,
    [wUpdBy]           BIGINT          DEFAULT ((0)) NULL,
    [wUpdDt]           DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    [wShareRatio]      NUMERIC (18, 4) CONSTRAINT [DF_eFBPlayTranAgent_wShareRatio] DEFAULT ((0)) NULL,
    CONSTRAINT [PK_eFBPlayTranAgent] PRIMARY KEY CLUSTERED ([RowID] ASC)
);








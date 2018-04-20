CREATE TABLE [dbo].[eForeignTranAgent] (
    [RowID]            BIGINT          IDENTITY (1, 1) NOT NULL,
    [wForeignTranRID]  BIGINT          NOT NULL,
    [wAgentCodeIn]     VARCHAR (14)    NULL,
    [wParticipantName] NVARCHAR (40)   NULL,
    [wParticipantType] VARCHAR (15)    NOT NULL,
    [wRatio]           NUMERIC (18, 4) DEFAULT ((0)) NOT NULL,
    [wCommRate]        NUMERIC (18, 4) DEFAULT ((0)) NOT NULL,
    [wUpdBy]           BIGINT          DEFAULT ((0)) NULL,
    [wUpdDt]           DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    CONSTRAINT [PK_eForeignTranAgent] PRIMARY KEY CLUSTERED ([RowID] ASC) WITH (DATA_COMPRESSION = PAGE)
);














GO

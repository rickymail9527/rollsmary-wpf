CREATE TABLE [dbo].[eTableTran] (
    [RowID]           BIGINT          NOT NULL,
    [wCompNo]         INT             NOT NULL,
    [wTableCodeIn]    VARCHAR (14)    NOT NULL,
    [wCurDateTime]    DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    [wAgentCodeIn]    VARCHAR (14)    NOT NULL,
    [wCustName]       NVARCHAR (100)  NOT NULL,
    [wBookDateTime]   DATETIME2 (7)   NULL,
    [wBookDateTimeTo] DATETIME2 (7)   NULL,
    [wInDateTime]     DATETIME2 (7)   NOT NULL,
    [wOutDateTime]    DATETIME2 (7)   NULL,
    [wCapital]        NUMERIC (18, 4) NULL,
    [wRemark]         NVARCHAR (200)  NULL,
    [wStatus]         CHAR (1)        NULL,
    [wUpdBy]          BIGINT          NOT NULL,
    [wUpdDt]          DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wCurrCode]       VARCHAR (3)     NULL,
    [wFxRate]         NUMERIC (12, 6) NULL,
    CONSTRAINT [PK_eTableTran] PRIMARY KEY CLUSTERED ([RowID] ASC)
);
















GO
CREATE NONCLUSTERED INDEX [PI_eTableTran01]
    ON [dbo].[eTableTran]([wUpdDt] ASC);


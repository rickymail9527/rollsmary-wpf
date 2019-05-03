CREATE TABLE [dbo].[eAgentAccountTypeTran] (
    [RowID]             BIGINT          IDENTITY (1, 1) NOT NULL,
    [wBatchNo]          INT             NOT NULL,
    [wDate]             DATE            NOT NULL,
    [wAgentCodeIn]      VARCHAR (14)    NOT NULL,
    [wAccountTypeFm]    VARCHAR (15)    NOT NULL,
    [wAccountTypeFmNum] INT             NULL,
    [wAccountTypeTo]    VARCHAR (30)    NOT NULL,
    [wAccountTypeToNum] INT             NULL,
    [wStatus]           CHAR (1)        NULL,
    [wUpdBy]            BIGINT          NULL,
    [wUpdDt]            DATETIME2 (7)   CONSTRAINT [DF_Now] DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    [wValidDate]        DATE            NULL,
    [wRolling]          NUMERIC (22, 4) DEFAULT ((0)) NULL,
    [wCompNo]           INT             NULL,
    CONSTRAINT [PK__eAgentAccountTypeTran] PRIMARY KEY CLUSTERED ([RowID] ASC) WITH (DATA_COMPRESSION = PAGE)
);












GO
CREATE NONCLUSTERED INDEX [PI__eAgentAccountTypeTran03]
    ON [dbo].[eAgentAccountTypeTran]([wBatchNo] ASC, [wAgentCodeIn] ASC) WITH (DATA_COMPRESSION = PAGE);


CREATE TABLE [dbo].[eBofoPayTranLog] (
    [RowID]          BIGINT          IDENTITY (1, 1) NOT NULL,
    [wCurDateTime]   DATETIME2 (7)   NOT NULL,
    [wAgentCodeIn]   VARCHAR (14)    NOT NULL,
    [wBofoPayTranNo] VARCHAR (30)    NOT NULL,
    [wCurrCode]      VARCHAR (3)     NOT NULL,
    [wAmount]        DECIMAL (18, 4) NOT NULL,
    CONSTRAINT [PK_eBofoPayTranLog] PRIMARY KEY CLUSTERED ([RowID] ASC)
);








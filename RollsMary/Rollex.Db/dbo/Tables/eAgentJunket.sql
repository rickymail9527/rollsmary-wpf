CREATE TABLE [dbo].[eAgentJunket] (
    [RowID]          BIGINT          NOT NULL,
    [wCompNo]        INT             DEFAULT ((0)) NOT NULL,
    [wAgentCodeIn]   VARCHAR (14)    NOT NULL,
    [wJunketID]      BIGINT          NOT NULL,
    [wJoinDate]      DATE            NULL,
    [wCredit]        NUMERIC (18, 4) DEFAULT ((0)) NOT NULL,
    [wCapital]       NUMERIC (18, 4) DEFAULT ((0)) NOT NULL,
    [wMthInterest]   NUMERIC (18, 4) DEFAULT ((0)) NOT NULL,
    [wTerminateDate] DATE            NULL,
    [wStatus]        CHAR (1)        DEFAULT ('A') NOT NULL,
    [wUpdBy]         BIGINT          NOT NULL,
    [wUpdDt]         DATETIME2 (7)   CONSTRAINT [DF__eAgentJun__wUpdD__39AFEC84] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    PRIMARY KEY CLUSTERED ([RowID] ASC)
);


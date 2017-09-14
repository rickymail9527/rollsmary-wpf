CREATE TABLE [dbo].[eIOUWarn] (
    [RowID]         BIGINT          IDENTITY (1, 1) NOT NULL,
    [wDate]         DATE            NULL,
    [wReportType]   VARCHAR (20)    NULL,
    [wRecType]      VARCHAR (5)     NULL,
    [wAgentCodeIn]  VARCHAR (14)    NULL,
    [wShowOverDue]  CHAR (1)        NULL,
    [wShowSubLevel] CHAR (1)        NULL,
    [wOverDueDays]  INT             NULL,
    [wMessage]      NVARCHAR (4000) NOT NULL,
    [wSendDateTime] DATETIME2 (7)   NULL,
    [wStatus]       CHAR (1)        DEFAULT ('O') NOT NULL,
    [wUpdBy]        BIGINT          NOT NULL,
    [wUpdDt]        DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wNeedNotSend]  CHAR (1)        DEFAULT ('N') NOT NULL,
    [wMType]        VARCHAR (10)    CONSTRAINT [DF__eIOUWarn__wType__0BF4DA23] DEFAULT (NULL) NOT NULL,
    CONSTRAINT [PK__eIOUWarn__FFEE7451560B1E0D] PRIMARY KEY CLUSTERED ([RowID] ASC) WITH (DATA_COMPRESSION = PAGE)
);
















GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'O = 待指示, I = 待發送, C = 已發送', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eIOUWarn', @level2type = N'COLUMN', @level2name = N'wStatus';


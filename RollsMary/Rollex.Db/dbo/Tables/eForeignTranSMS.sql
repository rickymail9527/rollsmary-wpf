CREATE TABLE [dbo].[eForeignTranSMS] (
    [RowID]              BIGINT          IDENTITY (1, 1) NOT NULL,
    [wDate]              DATE            NULL,
    [wSMSType]           VARCHAR (20)    NULL,
    [wRecType]           VARCHAR (5)     NULL,
    [wAgentCodeIn]       VARCHAR (14)    NULL,
    [wForeignTranRID]    BIGINT          NULL,
    [wForeignTranDtlRID] BIGINT          NULL,
    [wSMSRID]            BIGINT          NULL,
    [wMessage]           NVARCHAR (4000) NOT NULL,
    [wSendDateTime]      DATETIME2 (7)   NULL,
    [wStatus]            CHAR (1)        NULL,
    [wUpdBy]             BIGINT          NOT NULL,
    [wUpdDt]             DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wNeedNotSend]       CHAR (1)        NULL,
    CONSTRAINT [PK__eForeign__FFEE745103588B68] PRIMARY KEY CLUSTERED ([RowID] ASC) WITH (DATA_COMPRESSION = PAGE)
);














GO

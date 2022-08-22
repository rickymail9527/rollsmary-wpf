CREATE TABLE [dbo].[eOperateTranSMS] (
    [RowID]              BIGINT          IDENTITY (1, 1) NOT NULL,
    [wDate]              DATE            NULL,
    [wSMSType]           VARCHAR (20)    NULL,
    [wRecType]           VARCHAR (5)     NULL,
    [wAgentCodeIn]       VARCHAR (14)    NULL,
    [wOperateTranRID]    BIGINT          NULL,
    [wOperateTranDtlRID] BIGINT          NULL,
    [wMessage]           NVARCHAR (4000) NOT NULL,
    [wSendDateTime]      DATETIME2 (7)   NULL,
    [wStatus]            CHAR (1)        NULL,
    [wUpdBy]             BIGINT          NOT NULL,
    [wUpdDt]             DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wNeedNotSend]       CHAR (1)        NULL,
    [wSMSRID]            BIGINT          NULL,
    CONSTRAINT [eOperateTranSMS_pk] PRIMARY KEY CLUSTERED ([RowID] ASC) WITH (DATA_COMPRESSION = PAGE)
);
















GO

CREATE TABLE [dbo].[eBPlayTranSMS] (
    [RowID]            BIGINT          IDENTITY (1, 1) NOT NULL,
    [wDate]            DATE            NULL,
    [wSMSType]         VARCHAR (20)    NULL,
    [wRecType]         VARCHAR (5)     NULL,
    [wAgentCodeIn]     VARCHAR (14)    NULL,
    [wBPlayTranRID]    BIGINT          NULL,
    [wBPlayTranDtlRID] BIGINT          NULL,
    [wSMSRID]          BIGINT          NULL,
    [wMessage]         NVARCHAR (4000) NOT NULL,
    [wSendDateTime]    DATETIME2 (7)   NULL,
    [wStatus]          CHAR (1)        NOT NULL,
    [wUpdBy]           BIGINT          NOT NULL,
    [wUpdDt]           DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wNeedNotSend]     CHAR (1)        DEFAULT ('N') NULL,
    CONSTRAINT [PK__eBPlay__FFEE745103588B68] PRIMARY KEY CLUSTERED ([RowID] ASC)
);








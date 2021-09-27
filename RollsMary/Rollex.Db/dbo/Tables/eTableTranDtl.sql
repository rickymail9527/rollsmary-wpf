CREATE TABLE [dbo].[eTableTranDtl] (
    [RowID]            BIGINT          NOT NULL,
    [wTableTranRID]    BIGINT          NULL,
    [wProcessDateTime] DATETIME2 (7)   NULL,
    [wTranType]        VARCHAR (50)    NULL,
    [wMoneyType]       VARCHAR (50)    NULL,
    [wAmount]          NUMERIC (18, 4) NULL,
    [wChgTableTotal]   NUMERIC (18, 4) NULL,
    [wChgTableTo]      VARCHAR (50)    NULL,
    [wRemark]          NVARCHAR (200)  NULL,
    [wUpdBy]           BIGINT          NOT NULL,
    [wUpdDt]           DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    CONSTRAINT [PK_eTableTranDtl] PRIMARY KEY CLUSTERED ([RowID] ASC)
);








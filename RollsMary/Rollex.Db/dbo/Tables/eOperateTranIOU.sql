CREATE TABLE [dbo].[eOperateTranIOU] (
    [RowID]              BIGINT        IDENTITY (1, 1) NOT NULL,
    [wOperateTranDtlRID] BIGINT        NOT NULL,
    [wSPIOURID]          BIGINT        NULL,
    [wSPIOURefNo]        VARCHAR (15)  NULL,
    [wIOURID]            BIGINT        NOT NULL,
    [wIOUType]           VARCHAR (10)  NOT NULL,
    [wIOURefNo]          VARCHAR (15)  NOT NULL,
    [wUpdBy]             BIGINT        NULL,
    [wUpdDt]             DATETIME2 (7) DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    CONSTRAINT [eOperateTranIOU_pk] PRIMARY KEY CLUSTERED ([RowID] ASC) WITH (DATA_COMPRESSION = PAGE)
);
















GO

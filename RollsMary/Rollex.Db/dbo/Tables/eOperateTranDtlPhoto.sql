CREATE TABLE [dbo].[eOperateTranDtlPhoto] (
    [RowID]              BIGINT          IDENTITY (1, 1) NOT NULL,
    [wOperateTranDtlRID] BIGINT          NOT NULL,
    [wSeqNo]             INT             NOT NULL,
    [wPhoto]             VARBINARY (MAX) NULL,
    [wStatus]            CHAR (1)        CONSTRAINT [DF__tmp_ms_xx__wStat__790C22E1] DEFAULT ('O') NOT NULL,
    [wUpdBy]             BIGINT          DEFAULT ((0)) NOT NULL,
    [wUpdDt]             DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wImportRID]         BIGINT          NULL,
    [wGameSet]           INT             DEFAULT ((1)) NULL,
    [wTableName]         NVARCHAR (50)   DEFAULT ('') NULL,
    CONSTRAINT [eOperateTranDtlPhoto_pk] PRIMARY KEY CLUSTERED ([RowID] ASC) WITH (DATA_COMPRESSION = PAGE)
);
















GO

CREATE TABLE [dbo].[eForeignTranDtlPhoto] (
    [RowID]              BIGINT          IDENTITY (1, 1) NOT NULL,
    [wForeignTranDtlRID] BIGINT          NOT NULL,
    [wSeqNo]             INT             NOT NULL,
    [wPhoto]             VARBINARY (MAX) NULL,
    [wStatus]            CHAR (1)        CONSTRAINT [DF__tmp_ms_xx__wStat__60407517] DEFAULT ('O') NOT NULL,
    [wUpdBy]             BIGINT          DEFAULT ((0)) NOT NULL,
    [wUpdDt]             DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    CONSTRAINT [PK_eForeignTranDtlPhoto] PRIMARY KEY CLUSTERED ([RowID] ASC) WITH (DATA_COMPRESSION = PAGE)
);














GO

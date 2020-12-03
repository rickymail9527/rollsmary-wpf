CREATE TABLE [dbo].[eBPlayTranDtlPhoto] (
    [RowID]            BIGINT          IDENTITY (1, 1) NOT NULL,
    [wBPlayTranDtlRID] BIGINT          NOT NULL,
    [wSeqNo]           INT             NOT NULL,
    [wPhoto]           VARBINARY (MAX) NULL,
    [wStatus]          CHAR (1)        CONSTRAINT [DF__eBPlayTra__wStat__27BCF029] DEFAULT ('O') NOT NULL,
    [wUpdBy]           BIGINT          DEFAULT ((0)) NOT NULL,
    [wUpdDt]           DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    CONSTRAINT [PK_eBPlayTranDtlPhoto] PRIMARY KEY CLUSTERED ([RowID] ASC)
);








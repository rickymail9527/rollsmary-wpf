CREATE TABLE [dbo].[eFBPlayTranDtlPhoto] (
    [RowID]             BIGINT          IDENTITY (1, 1) NOT NULL,
    [wFBPlayTranDtlRID] BIGINT          NOT NULL,
    [wSeqNo]            INT             NOT NULL,
    [wPhoto]            VARBINARY (MAX) NULL,
    [wStatus]           CHAR (1)        CONSTRAINT [DF__eFBPlayTr__wStat__64B0EFD0] DEFAULT ('O') NOT NULL,
    [wUpdBy]            BIGINT          DEFAULT ((0)) NOT NULL,
    [wUpdDt]            DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    CONSTRAINT [PK_eFBPlayTranDtlPhoto] PRIMARY KEY CLUSTERED ([RowID] ASC)
);








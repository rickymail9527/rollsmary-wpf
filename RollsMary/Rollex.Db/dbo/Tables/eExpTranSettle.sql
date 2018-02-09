CREATE TABLE [dbo].[eExpTranSettle] (
    [RowID]       BIGINT          NOT NULL,
    [wCompNo]     INT             CONSTRAINT [DF__eExpTranS__wComp__1A69E950] DEFAULT ((0)) NOT NULL,
    [wCageCodeIn] VARCHAR (14)    CONSTRAINT [DF__eExpTranS__wCage__1B5E0D89] DEFAULT ('') NOT NULL,
    [wExpRID]     BIGINT          NULL,
    [wSettleRID]  BIGINT          NULL,
    [wAmount]     NUMERIC (18, 4) CONSTRAINT [DF__tmp_ms_xx__wAmou__36A7CBF9] DEFAULT ((0)) NULL,
    [wType]       VARCHAR (3)     CONSTRAINT [DF__tmp_ms_xx__wType__379BF032] DEFAULT ('') NULL,
    [wUpdBy]      BIGINT          NULL,
    [wUpdDt]      DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    CONSTRAINT [PK__eExpTranSettle__1975C517] PRIMARY KEY CLUSTERED ([RowID] ASC) WITH (DATA_COMPRESSION = PAGE)
);












CREATE TABLE [dbo].[eTelebetTranDtl] (
    [RowID]           BIGINT          NOT NULL,
    [wTelebetTranRid] BIGINT          NOT NULL,
    [wCurDateTime]    DATETIME2 (7)   CONSTRAINT [DF_eTelebetTranlDtl_wCurDateTime] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wType]           VARCHAR (20)    NOT NULL,
    [wAmount]         NUMERIC (18, 4) CONSTRAINT [DF_eTelebetTranDtl_wAmount] DEFAULT ((0)) NOT NULL,
    [wSysStatus]      CHAR (1)        CONSTRAINT [DF_eTelebetTranDtl_wSysStatus] DEFAULT ('O=Open C=Close') NOT NULL,
    [wResponseStatus] CHAR (1)        NOT NULL,
    [wHoldRefNo]      VARCHAR (15)    CONSTRAINT [DF_eTelebetTranDtl_wHoldRefNo] DEFAULT ('') NOT NULL,
    [wBPlayRefNo]     VARCHAR (15)    CONSTRAINT [DF_eTelebetTranDtl_wBPlayRefNo] DEFAULT ('') NOT NULL,
    [wUpdBy]          BIGINT          NOT NULL,
    [wUpdDt]          DATETIME2 (7)   CONSTRAINT [DF_eTelebetTranDtl_wUpdDt] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    CONSTRAINT [PK_eTelebetTranDtl] PRIMARY KEY CLUSTERED ([RowID] ASC)
);


CREATE TABLE [dbo].[eCustExternalRollDtl] (
    [RowID]                BIGINT          NOT NULL,
    [wCustExternalRollRid] BIGINT          NOT NULL,
    [wCurDateTime]         DATETIME2 (7)   CONSTRAINT [DF_eCustExternalRollDtl_wCurDateTime] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wType]                VARCHAR (20)    NOT NULL,
    [wAmount]              NUMERIC (18, 4) CONSTRAINT [DF_eCustExternalRollDtl_wAmount] DEFAULT ((0)) NOT NULL,
    [wSysStatus]           CHAR (1)        NOT NULL,
    [wResponseStatus]      CHAR (1)        NOT NULL,
    [wHoldRefNo]           VARCHAR (15)    CONSTRAINT [DF_eCustExternalRollDtl_wHoldRefNo] DEFAULT ('') NOT NULL,
    [wUpdBy]               BIGINT          NOT NULL,
    [wUpdDt]               DATETIME2 (7)   CONSTRAINT [DF_eCustExternalRollDtl_wUpdDt] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    CONSTRAINT [PK_eCustExternalRollDtl] PRIMARY KEY CLUSTERED ([RowID] ASC)
);




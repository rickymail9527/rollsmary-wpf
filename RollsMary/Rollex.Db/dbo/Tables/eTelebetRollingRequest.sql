CREATE TABLE [dbo].[eTelebetRollingRequest] (
    [RowID]         BIGINT          NOT NULL,
    [wCompNo]       INT             NOT NULL,
    [wCageCodeIn]   VARCHAR (14)    NOT NULL,
    [wCurDateTime]  DATETIME2 (7)   NOT NULL,
    [wTranNo]       VARCHAR (30)    NOT NULL,
    [wCustomerRid]  BIGINT          NOT NULL,
    [wRollTranRid]  BIGINT          NOT NULL,
    [wChipCode]     VARCHAR (10)    NOT NULL,
    [wCurrCode]     VARCHAR (3)     NOT NULL,
    [wAmount]       NUMERIC (18, 4) NOT NULL,
    [wStatus]       CHAR (1)        NOT NULL,
    [wTableDesc]    NVARCHAR (20)   NOT NULL,
    [wRequestUpdBy] BIGINT          NOT NULL,
    [wUpdBy]        BIGINT          NOT NULL,
    [wUpdDt]        DATETIME2 (7)   NOT NULL,
    CONSTRAINT [PK_eTelebetRollingRequest] PRIMARY KEY CLUSTERED ([RowID] ASC)
);


CREATE TABLE [dbo].[eTelebetPropsChipTran] (
    [RowID]        BIGINT          NOT NULL,
    [wCompNo]      INT             NOT NULL,
    [wCageCodeIn]  VARCHAR (14)    NOT NULL,
    [wType]        VARCHAR (20)    NOT NULL,
    [wDate]        DATE            NOT NULL,
    [wCurDateTime] DATETIME2 (7)   NOT NULL,
    [wShift]       CHAR (1)        NOT NULL,
    [wChipCode]    VARCHAR (10)    NOT NULL,
    [wCurrCode]    VARCHAR (3)     NOT NULL,
    [wAmount]      NUMERIC (18, 4) NOT NULL,
    [wRemark]      NVARCHAR (500)  NOT NULL,
    [wUpdBy]       BIGINT          NOT NULL,
    [wUpdDt]       DATETIME2 (7)   NOT NULL,
    CONSTRAINT [PK_eTelebetPropsChipTran_1] PRIMARY KEY CLUSTERED ([RowID] ASC)
);


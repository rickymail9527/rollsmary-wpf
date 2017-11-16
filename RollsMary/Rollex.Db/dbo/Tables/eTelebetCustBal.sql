CREATE TABLE [dbo].[eTelebetCustBal] (
    [RowID]        BIGINT          IDENTITY (1, 1) NOT NULL,
    [wType]        VARCHAR (20)    NOT NULL,
    [wAgentCodeIn] VARCHAR (14)    NOT NULL,
    [wCustomerRid] BIGINT          NOT NULL,
    [wCurrCode]    VARCHAR (3)     NOT NULL,
    [wAmount]      NUMERIC (18, 4) NOT NULL,
    [wUpdDt]       DATETIME2 (7)   NOT NULL,
    CONSTRAINT [PK_eTelebetCustBal] PRIMARY KEY CLUSTERED ([RowID] ASC)
);


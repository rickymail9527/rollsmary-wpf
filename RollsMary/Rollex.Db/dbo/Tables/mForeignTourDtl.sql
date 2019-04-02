CREATE TABLE [dbo].[mForeignTourDtl] (
    [RowID]               BIGINT          IDENTITY (1, 1) NOT NULL,
    [wForeignTourRID]     BIGINT          NOT NULL,
    [wCustomerRid]        BIGINT          NULL,
    [wCapitalAmt]         NUMERIC (18, 4) CONSTRAINT [DF__mForeignT__wCapi__320F9613] DEFAULT ((0)) NULL,
    [wRemark]             NVARCHAR (1000) NULL,
    [wUpdBy]              BIGINT          NOT NULL,
    [wUpdDt]              DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wCapitalType]        VARCHAR (15)    NULL,
    [wStatus]             CHAR (1)        NULL,
    [wTerminatedDateTime] DATETIME2 (7)   NULL,
    [wCustExtID]          NVARCHAR (20)   NULL,
    [wCustExtName]        NVARCHAR (50)   NULL,
    CONSTRAINT [PK_mForeignTourDtl] PRIMARY KEY CLUSTERED ([RowID] ASC)
);
















GO

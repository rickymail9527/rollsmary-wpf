CREATE TABLE [test].[mAgentRemarkHis_caga] (
    [RowID]           BIGINT          IDENTITY (1, 1) NOT NULL,
    [wCompNo]         INT             NOT NULL,
    [wCageCodeIn]     NVARCHAR (10)   NOT NULL,
    [wAgentCodeIn]    NVARCHAR (18)   NOT NULL,
    [wCurDateTime]    DATETIME2 (7)   NOT NULL,
    [wForCompNo]      INT             NULL,
    [wRemark]         NVARCHAR (2000) NOT NULL,
    [wLocation]       NVARCHAR (200)  NOT NULL,
    [wImportance]     SMALLINT        NOT NULL,
    [wExpireDatetime] DATETIME2 (6)   NULL,
    [wCrtBy]          BIGINT          NOT NULL,
    [wUserLineGrp]    VARCHAR (10)    NOT NULL,
    [wType]           VARCHAR (10)    NOT NULL,
    [wUpdBy]          BIGINT          NULL,
    [wUpdDt]          DATETIME        NULL,
    [wCrtDept]        VARCHAR (30)    NULL
);


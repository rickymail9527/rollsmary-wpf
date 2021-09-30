CREATE TABLE [test].[mAgentRemarkHis] (
    [wAgentCode]  NVARCHAR (50)  NULL,
    [wAgentCName] NVARCHAR (58)  NULL,
    [wImportant]  INT            NULL,
    [wExpiryDate] DATETIME       NULL,
    [wRemark]     NVARCHAR (297) NULL,
    [wCrtBy]      NVARCHAR (50)  NULL,
    [wCrtDept]    NVARCHAR (50)  NULL,
    [wUpdBy]      NVARCHAR (50)  NULL,
    [wUpdDt]      DATETIME       NULL,
    [wToDept]     NVARCHAR (50)  NULL,
    [RowID]       BIGINT         IDENTITY (1, 1) NOT NULL,
    [wToDeptCode] VARCHAR (50)   NULL,
    CONSTRAINT [mAgentRemarkHis_pk] PRIMARY KEY CLUSTERED ([RowID] ASC)
);




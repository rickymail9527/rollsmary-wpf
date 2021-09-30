CREATE TABLE [test].[eRecordLog] (
    [RowID]         BIGINT         IDENTITY (1, 1) NOT NULL,
    [wRecordType]   NVARCHAR (20)  NULL,
    [wComputerName] NVARCHAR (30)  NULL,
    [wAgentCodeIn]  NVARCHAR (18)  NULL,
    [wPage]         NVARCHAR (50)  NULL,
    [wPageName]     NVARCHAR (50)  NULL,
    [wAction]       NVARCHAR (10)  NULL,
    [wImgType]      NVARCHAR (50)  NULL,
    [wCompNo]       INT            NULL,
    [wUserRID]      BIGINT         NULL,
    [wDateTime]     DATETIME       NULL,
    [wMacAddress]   NVARCHAR (100) NULL,
    CONSTRAINT [PK_eRecordLog] PRIMARY KEY CLUSTERED ([RowID] ASC)
);




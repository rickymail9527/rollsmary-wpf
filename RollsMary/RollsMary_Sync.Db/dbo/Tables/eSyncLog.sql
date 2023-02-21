CREATE TABLE [dbo].[eSyncLog] (
    [RowID]        BIGINT         IDENTITY (1, 1) NOT NULL,
    [wCurDateTime] DATETIME       NULL,
    [wCompNo]      INT            NULL,
    [wCageCodeIn]  VARCHAR (10)   NULL,
    [wAgentCodeIn] NVARCHAR (18)  NULL,
    [wAgentCode]   NVARCHAR (20)  NULL,
    [wApiName]     NVARCHAR (50)  NULL,
    [wTableName]   NVARCHAR (50)  NULL,
    [wImportRid]   BIGINT         NULL,
    [wImportKey]   NVARCHAR (50)  NULL,
    [wContentFrom] NVARCHAR (100) NULL,
    [wContent]     NVARCHAR (MAX) NULL,
    [wAction]      NVARCHAR (10)  NULL,
    [wResult]      NVARCHAR (MAX) NULL,
    CONSTRAINT [PK_eSyncLog] PRIMARY KEY CLUSTERED ([RowID] ASC)
);


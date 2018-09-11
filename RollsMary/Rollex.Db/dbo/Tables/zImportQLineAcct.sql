CREATE TABLE [dbo].[zImportQLineAcct] (
    [RowID]                 INT           IDENTITY (1, 1) NOT NULL,
    [wAgentCode_Old]        NVARCHAR (20) NULL,
    [wAgentCode_New]        NVARCHAR (20) NULL,
    [wAgentCode_NewShare]   NVARCHAR (20) NULL,
    [wAgentCodeIn_Old]      NVARCHAR (18) NULL,
    [wAgentCodeIn_New]      NVARCHAR (18) NULL,
    [wAgentCodeIn_NewShare] NVARCHAR (18) NULL,
    [wLevel]                TINYINT       NULL,
    [wProblem]              NVARCHAR (20) NULL,
    [wStatus]               NVARCHAR (1)  NULL,
    CONSTRAINT [PK_zImportQLineAcct] PRIMARY KEY CLUSTERED ([RowID] ASC) WITH (DATA_COMPRESSION = PAGE)
);






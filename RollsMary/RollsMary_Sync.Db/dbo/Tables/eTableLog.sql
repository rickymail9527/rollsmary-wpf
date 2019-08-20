CREATE TABLE [dbo].[eTableLog] (
    [RowID]        BIGINT         IDENTITY (1, 1) NOT NULL,
    [wCompNo]      INT            NULL,
    [wCageCodeIn]  NVARCHAR (10)  NULL,
    [wAgentCodeIn] NVARCHAR (18)  NULL,
    [wTableRowNo]  BIGINT         NULL,
    [wTableName]   NVARCHAR (50)  NOT NULL,
    [wContentOld]  NVARCHAR (MAX) NULL,
    [wContentNew]  NVARCHAR (MAX) NULL,
    [wOperation]   VARCHAR (5)    NOT NULL,
    [wUpdBy]       BIGINT         NULL,
    [wUpdDt]       DATETIME       NULL,
    CONSTRAINT [PK_eTableLog] PRIMARY KEY CLUSTERED ([RowID] ASC)
);


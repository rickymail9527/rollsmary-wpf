CREATE TABLE [dbo].[eDeptCommunication] (
    [RowID]        BIGINT         NOT NULL,
    [wFunctionCd]  VARCHAR (50)   NOT NULL,
    [wCompNo]      INT            NOT NULL,
    [wAgentCodeIn] VARCHAR (14)   NOT NULL,
    [wRefNo]       VARCHAR (50)   NOT NULL,
    [wRefRid]      BIGINT         NOT NULL,
    [wRefTable]    VARCHAR (50)   NOT NULL,
    [wFmDeptRid]   BIGINT         NOT NULL,
    [wToDeptRid]   BIGINT         NOT NULL,
    [wStatus]      CHAR (1)       NOT NULL,
    [wData]        NVARCHAR (MAX) NOT NULL,
    [wCurDateTime] DATETIME2 (7)  CONSTRAINT [DF_eDeptCommuncation_wCurDateTime] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wUpdDt]       DATETIME2 (7)  CONSTRAINT [DF_eDeptCommuncation_wUpdDt] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wUpdBy]       BIGINT         NOT NULL,
    [wCreateBy]    BIGINT         NOT NULL,
    CONSTRAINT [PK_eDeptCommuncation] PRIMARY KEY CLUSTERED ([RowID] ASC)
);

